import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../data/database.dart';
import 'artwork.dart';
import 'instrument_widgets.dart';
import 'theme.dart';

/// One episode row: still, title, progress, watched toggle and menu.
class EpisodeCard extends StatefulWidget {
  const EpisodeCard({
    super.key,
    required this.episode,
    required this.onTap,
    required this.onPlayFromStart,
    required this.onToggleWatched,
    required this.onClearMeta,
    required this.onMarkPreviousWatched,
    required this.onUnsort,
    required this.onLongPress,
    required this.selecting,
    required this.selected,
    this.onRefetchMeta,
  });
  final Episode episode;
  final bool selecting;
  final bool selected;
  final VoidCallback onLongPress;
  final VoidCallback onMarkPreviousWatched;
  final VoidCallback onUnsort;
  final VoidCallback onTap;
  final VoidCallback onPlayFromStart;
  final VoidCallback onToggleWatched;
  final VoidCallback onClearMeta;
  final VoidCallback? onRefetchMeta;

  @override
  State<EpisodeCard> createState() => EpisodeCardState();
}

class EpisodeCardState extends State<EpisodeCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.episode;
    final theme = Theme.of(context);
    final name = e.tmdbTitle ?? e.title;
    final progress = (e.positionMs > 0 && e.durationMs > 0)
        ? (e.positionMs / e.durationMs).clamp(0.0, 1.0)
        : 0.0;
    final number = e.endEpisode != null
        ? '${e.episode}-${e.endEpisode}'
        : '${e.episode}';
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onFocusChange: (v) => setState(() => _hover = v),
        child: Container(
          color: widget.selected
              ? Ui.selected
              : (_hover ? Ui.surfaceHover : Colors.transparent),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 56,
                height: 126,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: widget.selecting
                      ? Checkbox(
                          value: widget.selected,
                          onChanged: (_) => widget.onTap(),
                        )
                      : Text(
                          number,
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: Ui.displayFamily,
                            fontSize: 36,
                            height: 1,
                            color: Ui.dim,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 20),
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(color: Ui.outline),
                ),
                child: SizedBox(
                  width: 224,
                  height: 126,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: e.missing ? 0.3 : (e.watched ? 0.55 : 1),
                        child: ArtworkImage(
                          path: e.stillFile,
                          cacheWidth: 560,
                          placeholderIcon: Icons.movie_outlined,
                        ),
                      ),
                      if (e.missing)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            color: Colors.black87,
                            child: const Text(
                              'FILE MISSING',
                              key: Key('missing-badge'),
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.1,
                                color: Ui.attention,
                              ),
                            ),
                          ),
                        ),
                      if (e.watched)
                        const Positioned(
                          top: 6,
                          right: 6,
                          child: ColoredBox(
                            color: Ui.blue,
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Ui.onAccent,
                              ),
                            ),
                          ),
                        ),
                      if (progress > 0)
                        Positioned(
                          left: 6,
                          right: 6,
                          bottom: 6,
                          child: CellProgress(
                            value: progress,
                            height: 4,
                            track: const Color(0xB3000000),
                          ),
                        ),
                      AnimatedOpacity(
                        opacity: _hover && !e.missing ? 1 : 0,
                        duration: const Duration(milliseconds: 120),
                        child: Container(
                          color: Colors.black45,
                          child: const Icon(
                            Icons.play_circle_outline,
                            size: 48,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name ?? 'Episode ${e.episode}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (e.runtime != null)
                          Text(
                            '  ${e.runtime} min',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Ui.dim,
                            ),
                          ),
                        IconButton(
                          tooltip: e.watched
                              ? 'Mark unwatched'
                              : 'Mark watched',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            e.watched
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 20,
                            color: e.watched ? Ui.blue : Ui.dim,
                          ),
                          onPressed: widget.onToggleWatched,
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Episode actions',
                          icon: const Icon(Icons.more_vert_rounded, size: 20),
                          onSelected: (v) {
                            if (v == 'toggle') widget.onToggleWatched();
                            if (v == 'previous') widget.onMarkPreviousWatched();
                            if (v == 'unsort') widget.onUnsort();
                            if (v == 'select') widget.onLongPress();
                            if (v == 'start') widget.onPlayFromStart();
                            if (v == 'clear') widget.onClearMeta();
                            if (v == 'refetch') widget.onRefetchMeta?.call();
                          },
                          itemBuilder: (_) => [
                            if (e.positionMs > 0)
                              const PopupMenuItem(
                                value: 'start',
                                child: Caps('Play from start'),
                              ),
                            if (e.positionMs > 0) const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'previous',
                              child: Caps('Mark all previous watched'),
                            ),
                            const PopupMenuItem(
                              value: 'select',
                              child: Caps('Select'),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'clear',
                              child: Caps('Clear metadata'),
                            ),
                            if (widget.onRefetchMeta != null)
                              const PopupMenuItem(
                                value: 'refetch',
                                child: Caps('Re-fetch metadata'),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'unsort',
                              child: Caps('Move to Unsorted'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      e.overview ?? p.basename(e.filePath),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Ui.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
