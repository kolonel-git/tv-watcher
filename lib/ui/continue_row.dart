import 'package:flutter/material.dart';

import 'theme.dart';
import '../data/database.dart';
import 'artwork.dart';
import 'instrument_widgets.dart';
import 'play.dart';

/// Home row of shows in progress. Each card resumes the right episode.
class ContinueRow extends StatefulWidget {
  const ContinueRow({super.key, required this.db});
  final AppDatabase db;

  @override
  State<ContinueRow> createState() => _ContinueRowState();
}

class _ContinueRowState extends State<ContinueRow> {
  AppDatabase get db => widget.db;
  late final Stream<List<ContinueItem>> _items = db.watchContinueWatching();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ContinueItem>>(
      stream: _items,
      builder: (context, snap) {
        final items = snap.data ?? const <ContinueItem>[];
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Text(Ui.caps('Continue watching'), style: Ui.sectionTitle),
            ),
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (context, i) => ContinueCard(
                  item: items[i],
                  onTap: () =>
                      openEpisode(context, db, items[i].show, items[i].episode),
                ),
              ),
            ),
            // Hairline between this section and the one below.
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Divider(),
            ),
          ],
        );
      },
    );
  }
}

class ContinueCard extends StatefulWidget {
  const ContinueCard({super.key, required this.item, required this.onTap});
  final ContinueItem item;
  final VoidCallback onTap;

  @override
  State<ContinueCard> createState() => _ContinueCardState();
}

class _ContinueCardState extends State<ContinueCard> {
  bool _active = false;

  void _set(bool v) {
    if (_active != v) setState(() => _active = v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final e = item.episode;
    final resuming = item.resumeMs > 0;
    final progress = (resuming && e.durationMs > 0)
        ? (e.positionMs / e.durationMs).clamp(0.0, 1.0)
        : 0.0;
    final name = e.tmdbTitle ?? e.title;
    final image = artworkFile(e.stillFile) != null
        ? e.stillFile
        : item.show.backdropFile;

    return MouseRegion(
      onEnter: (_) => _set(true),
      onExit: (_) => _set(false),
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: _set,
        child: SizedBox(
          width: 256,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CornerBrackets(
                active: _active,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: _active ? Ui.accent : Ui.outline),
                  ),
                  child: SizedBox(
                    height: 144,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ArtworkImage(
                          path: image,
                          cacheWidth: 640,
                          placeholderLabel:
                              item.show.tmdbName ?? item.show.name,
                        ),
                        Container(
                          color: _active ? Colors.black45 : Colors.black26,
                          child: const Icon(
                            Icons.play_circle_outline,
                            size: 44,
                          ),
                        ),
                        if (resuming)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              color: const Color(0xB3000000),
                              child: Text(
                                '[${formatDurationMs(item.resumeMs)}]',
                                style: theme.textTheme.labelSmall,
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
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.show.tmdbName ?? item.show.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'S${e.season}E${e.episode}${name != null ? ' · $name' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: Ui.muted),
              ),
              Text(
                resuming
                    ? 'Resume at ${formatDurationMs(item.resumeMs)}'
                    : 'Up next',
                style: theme.textTheme.bodySmall?.copyWith(color: Ui.dim),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
