// Shared fake data and helpers for the four TV Watcher UI mockups.
// Mockups only: nothing here touches the real app.
const SHOWS = [
  ['Harbor Lights', 3, 24, 0.62],
  ['Northern Line', 2, 16, 0.0],
  ['Static Bloom', 1, 8, 1.0],
  ['The Long Quiet', 4, 38, 0.35],
  ['Paper Moons', 2, 20, 0.0],
  ['Meridian', 5, 52, 0.88],
  ['Salt & Iron', 1, 10, 0.0],
  ['Night Shift', 3, 30, 0.12],
  ['Glass Orchard', 2, 14, 1.0],
  ['Low Tide', 1, 6, 0.0],
  ['Copper Hill', 6, 60, 0.5],
  ['Signal Fire', 2, 18, 0.0],
];

const CONTINUE = [
  ['Harbor Lights', 'S03E07', 'The Quiet Pier', 0.28, '00:12:33'],
  ['The Long Quiet', 'S04E02', 'Weather Station', 0.64, '00:27:10'],
  ['Meridian', 'S05E11', 'Zero Hour', 0.09, '00:04:02'],
  ['Night Shift', 'S03E01', 'Clocking In', 0.0, '00:00:00'],
];

// Seeded pseudo-random so posters stay stable between loads.
function rng(seed) {
  let s = seed * 9301 + 49297;
  return () => ((s = (s * 9301 + 49297) % 233280) / 233280);
}

// A procedural "poster": sky, a sun or moon, ridges, and a figure bar.
// `pal` = [sky, sun, ridge1, ridge2, ink]
function posterSVG(i, pal, w = 200, h = 300) {
  const r = rng(i + 3);
  const sunX = 40 + r() * (w - 80), sunY = 50 + r() * 90, sunR = 18 + r() * 26;
  let ridges = '';
  for (let k = 0; k < 3; k++) {
    const base = h * (0.52 + k * 0.14);
    let d = `M0 ${h} L0 ${base}`;
    for (let x = 0; x <= w; x += 20) d += ` L${x} ${base - r() * 38 + k * 4}`;
    d += ` L${w} ${h} Z`;
    ridges += `<path d="${d}" fill="${pal[2 + (k % 2)]}" opacity="${0.55 + k * 0.2}"/>`;
  }
  const fig = 6 + r() * 6, fx = 30 + r() * (w - 60);
  return `<svg viewBox="0 0 ${w} ${h}" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg">
    <rect width="${w}" height="${h}" fill="${pal[0]}"/>
    <circle cx="${sunX}" cy="${sunY}" r="${sunR}" fill="${pal[1]}"/>
    ${ridges}
    <rect x="${fx}" y="${h * 0.62}" width="${fig}" height="${h * 0.2}" fill="${pal[4]}"/>
    <circle cx="${fx + fig / 2}" cy="${h * 0.6}" r="${fig * 0.7}" fill="${pal[4]}"/>
  </svg>`;
}

// A wide 16:9 video frame scene for the player mockups.
function sceneSVG(pal, w = 960, h = 540) {
  return `<svg viewBox="0 0 ${w} ${h}" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg">
    <rect width="${w}" height="${h}" fill="${pal[0]}"/>
    <circle cx="${w * 0.72}" cy="${h * 0.3}" r="${h * 0.13}" fill="${pal[1]}"/>
    <path d="M0 ${h * 0.66} L${w * 0.12} ${h * 0.55} L${w * 0.24} ${h * 0.63} L${w * 0.38} ${h * 0.5} L${w * 0.52} ${h * 0.64} L${w * 0.7} ${h * 0.52} L${w * 0.86} ${h * 0.62} L${w} ${h * 0.54} L${w} ${h} L0 ${h} Z" fill="${pal[2]}"/>
    <path d="M0 ${h * 0.8} L${w * 0.2} ${h * 0.74} L${w * 0.45} ${h * 0.82} L${w * 0.7} ${h * 0.73} L${w} ${h * 0.8} L${w} ${h} L0 ${h} Z" fill="${pal[3]}"/>
    <rect x="${w * 0.46}" y="${h * 0.6}" width="${w * 0.012}" height="${h * 0.2}" fill="${pal[4]}"/>
    <rect x="${w * 0.44}" y="${h * 0.58}" width="${w * 0.016}" height="${h * 0.022}" fill="${pal[4]}"/>
    <rect x="${w * 0.30}" y="${h * 0.69}" width="${w * 0.14}" height="${h * 0.012}" fill="${pal[4]}"/>
  </svg>`;
}

// 1.5px outline icons on a 24 grid.
const ICON = {
  play: '<svg viewBox="0 0 24 24"><path d="M7 4v16l13-8z" fill="currentColor"/></svg>',
  pause: '<svg viewBox="0 0 24 24"><path d="M6 4h4v16H6zM14 4h4v16h-4z" fill="currentColor"/></svg>',
  back: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 12a8 8 0 1 0 3-6.2M4 4v5h5"/><text x="12" y="15.5" font-size="7" text-anchor="middle" fill="currentColor" stroke="none">10</text></svg>',
  fwd: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M20 12a8 8 0 1 1-3-6.2M20 4v5h-5"/><text x="12" y="15.5" font-size="7" text-anchor="middle" fill="currentColor" stroke="none">10</text></svg>',
  vol: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 9h4l5-4v14l-5-4H4zM16 9a4 4 0 0 1 0 6M18.5 6.5a7.5 7.5 0 0 1 0 11"/></svg>',
  subs: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="3" y="5" width="18" height="14"/><path d="M7 11h4M13 11h4M7 15h2M11 15h6"/></svg>',
  audio: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 14v-2a8 8 0 0 1 16 0v2M4 14h4v6H4zM16 14h4v6h-4z"/></svg>',
  full: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/></svg>',
  gear: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/></svg>',
  next: '<svg viewBox="0 0 24 24"><path d="M5 4v16l11-8zM18 4h2v16h-2z" fill="currentColor"/></svg>',
  search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="11" cy="11" r="6"/><path d="M16 16l5 5"/></svg>',
  folder: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M3 6h7l2 2h9v11H3z"/></svg>',
  tv: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="3" y="6" width="18" height="12"/><path d="M8 21h8M9 3l3 3 3-3"/></svg>',
  heart: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M12 20s-8-5-8-11a4.5 4.5 0 0 1 8-2.5A4.5 4.5 0 0 1 20 9c0 6-8 11-8 11z"/></svg>',
  chev: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M8 10l4 4 4-4"/></svg>',
  close: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M6 6l12 12M18 6L6 18"/></svg>',
  warn: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M12 3l10 18H2zM12 10v5M12 17.5v.5"/></svg>',
  asterisk: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M12 2v20M3.3 7l17.4 10M3.3 17L20.7 7"/></svg>',
};

// Scale the fixed 1280px "screens" to fit the window width.
function fitScreens() {
  const z = Math.min(1, (window.innerWidth - 32) / 1280);
  document.documentElement.style.setProperty('--z', z);
}
window.addEventListener('resize', fitScreens);
window.addEventListener('DOMContentLoaded', fitScreens);
