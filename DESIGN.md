# Design

**Instrument readout.** Near-black greys, monospace type, 1px outlines, square corners, and two signal colours with fixed roles. The artwork still carries the screen; the interface reads like a precise instrument around it.
Tokens live in [lib/ui/theme.dart](lib/ui/theme.dart) (`Ui`, `buildTheme()`); custom components in [lib/ui/instrument_widgets.dart](lib/ui/instrument_widgets.dart). Use them, never raw colours. The mockup this came from: `design/mockups/instrument.html`.

## Colour
- Surfaces, darkest to lightest: `bg` 07080A, `surface` 0F1114, `surfaceHover` 0B0D10, `selected` 14171B. `surfaceHigh` 090A0C is for menus, dialogs and the player panel (solid, framed, no shadow).
- Lines: `outline` 3A3D42, always 1px.
- Text: `text` D9D9D6, `muted` 8A8C90 (secondary, 5.5:1), `dim` 7A7D82 (tertiary, 4.8:1). All >= 4.5:1 on `bg` (checked in `player_panel_test.dart`).
- **Pink `accent` E8508C = action and attention:** primary buttons, focus, hover frame, the current playhead, NEW / Needs match badges, warnings, the emphasised play/pause control, resume strips on posters. Text on pink is `onAccent` 0B0D10.
- **Blue `blue` 3D7BEA = state and data:** selected chips, progress and watched cells, slider and stepper values, switches, menu checks, "watched" status. `blueBright` 8DB4F4 for the slider thumb, `blueDeep` 26499A for tints and the hero tint only (too dark to fill cells).
- `alert` 2A0E1C is the warning/error panel; `danger` FF5A3C (warm red-orange) is only for destructive actions, always with an icon and a verb, never colour alone.
- Rules: pink + blue together stay under ~15% of any screen. Exactly two hues. No gradients except existing scrims, the show hero tint and the volume cone. Never use colour alone to carry meaning.

## Shape and space
- Radius 0 everywhere (`rSm = rMd = rLg = 0`). Spacing scale 4, 8, 12, 16, 24, 32.
- Depth: none. Menus, dialogs, snackbars and the panel are solid `surfaceHigh` with a 1px outline; no shadows, no blur.
- Focus and hover: hover or keyboard focus on a tile draws pink corner brackets plus a pink frame (`CornerBrackets`).

## Type
IBM Plex Mono (400 / 500 / 600) for everything; Anton for the show title only. Both bundled, SIL OFL (`assets/fonts/OFL-*.txt`).
- Sizes: display 80 (Anton) / title 18, 15, 13 / body 14, 13, 12 / label 12, 11. **11px is the floor** for functional text.
- Chrome labels (buttons, chips, menu rows, headings, badges) are uppercase with wide tracking: use `Caps` or `Ui.caps`. Content (show and episode names, descriptions) keeps its case.
- Times are `[00:12:33]`. The wordmark is `[TV WATCHER]` with pink brackets.
- Subtitles keep their own typeface and style settings; the theme font does not apply to them.

## Components
- Cells: progress bars, sliders and the seek bar are drawn as rows of square cells (`CellProgress`, `CellSliderTrackShape`, `BarThumbShape`). Behaviour stays continuous. Switches are a two-state `[ OFF | ON ]` bar (`InstrumentSwitch`).
- Posters carry meaning: unwatched shows keep their colour, a fully watched show is greyscale with a WATCHED badge, a part-watched show has a thin pink cell strip. No scanlines or tint over artwork.
- Warnings: a hazard stripe (`HazardStrip`) marks the home note and the File not found dialog (alert tint, pink frame).
- Menus, dialogs, snackbars and tooltips are themed globally; menus open **under** their button.
- Player: one settings panel docked above the control bar (root: Subtitles, Audio, Playback, Shortcuts; 'Subtitle settings' lives only inside the Subtitles page). Play/pause is the one pink-outlined control. The red-to-yellow volume cone is now square bars from blue (quiet) to pink (loud), still centred on the volume icon.
- Subtitles: a text overlay (`SubtitleLayer`) above the control bar; drag anywhere (x and y), double-click resets, position saved. Flutter rule: `Positioned` must be a direct Stack child, never under a builder.
- Controls: icon size 24 (play 30), always with a tooltip; the control bar auto-hides after 3 s.
- Show page: eroded Anton title (the one loud element), season chips (up to 6 seasons, dropdown beyond), visible Select button, inline watched toggle on each episode, grouped overflow menu.
- Player Playback page: chips for speed and aspect, a `-` value `+` stepper per delay (tap the value to zero it), a hardware decoding switch, and a reset button. Changes are confirmed by a small pink message at the top of the video.
- Settings: one centered column (max 760 px) of titled sections; each row has a label, optional one-line help and a control on the right (switch, 260 px dropdown, 280 px slider). Dependent rows dim while their switch is off. Changes save immediately; there is no Save button.
- Home: wordmark, search, sort, unsorted shortcut (when files wait), Library menu. Section titles ("Continue watching", "All shows") use `Ui.sectionTitle` (15px, a step above the 12px chrome labels) and a hairline separates the two sections.

## Not built yet (in the mockup, deferred)
Scanline texture and a "Texture" setting, terminal-style dialog title bars with ×, hover time tooltip and chapter ticks on the seek bar (waits for Sprint 10), blinking block caret in the search field.
