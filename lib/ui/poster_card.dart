import 'package:flutter/material.dart';

import 'artwork.dart';
import 'instrument_widgets.dart';
import 'theme.dart';

/// Colour filter for a poster whose show is fully watched: greyscale and a
/// little darker, so unwatched shows keep their colour and stand out.
const watchedFilter = ColorFilter.matrix(<double>[
  0.153, 0.515, 0.052, 0, 0, //
  0.153, 0.515, 0.052, 0, 0,
  0.153, 0.515, 0.052, 0, 0,
  0, 0, 0, 1, 0,
]);

/// Poster tile: 2:3 poster. Hover or keyboard focus draws pink corner
/// brackets and a pink frame. A fully watched show turns greyscale; a show
/// part way through gets a thin pink progress strip.
class PosterCard extends StatefulWidget {
  const PosterCard({
    super.key,
    required this.title,
    required this.posterFile,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.watchedFraction = 0,
  });

  final String title;
  final String? posterFile;
  final String? subtitle;

  /// Small label on the poster corner, e.g. "Needs match".
  final String? badge;

  /// Share of the show's episodes watched, 0..1.
  final double watchedFraction;
  final VoidCallback onTap;

  @override
  State<PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends State<PosterCard> {
  bool _active = false;

  void _set(bool v) {
    if (_active != v) setState(() => _active = v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = widget.watchedFraction >= 1;
    final partial = widget.watchedFraction > 0 && !done;
    Widget art = ArtworkImage(
      path: widget.posterFile,
      cacheWidth: 640,
      placeholderLabel: widget.title,
    );
    if (done) art = ColorFiltered(colorFilter: watchedFilter, child: art);
    return MouseRegion(
      onEnter: (_) => _set(true),
      onExit: (_) => _set(false),
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: _set,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CornerBrackets(
                active: _active,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _active ? Ui.accent : Ui.outline,
                        ),
                      ),
                      child: art,
                    ),
                    if (widget.badge != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          color: Ui.accent,
                          child: Text(
                            Ui.caps(widget.badge!),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Ui.onAccent,
                            ),
                          ),
                        ),
                      )
                    else if (done)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xC0000000),
                            border: Border.all(color: Ui.outline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 6, height: 6, color: Ui.blue),
                              const SizedBox(width: 6),
                              Text(
                                'WATCHED',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Ui.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (partial)
                      Positioned(
                        left: 1,
                        right: 1,
                        bottom: 1,
                        child: CellProgress(
                          value: widget.watchedFraction,
                          color: Ui.accent,
                          height: 4,
                          track: const Color(0xCC000000),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
            if (widget.subtitle != null)
              Text(
                widget.subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: Ui.dim),
              ),
          ],
        ),
      ),
    );
  }
}
