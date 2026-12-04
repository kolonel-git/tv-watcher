import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Slider track drawn as a row of small square cells, like an instrument
/// readout. Behaviour is unchanged: the value is still continuous.
class CellSliderTrackShape extends SliderTrackShape with BaseSliderTrackShape {
  const CellSliderTrackShape({this.gap = 2.0, this.cellWidth = 6.0});

  final double gap;
  final double cellWidth;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final active = Paint()..color = sliderTheme.activeTrackColor ?? Ui.blue;
    final inactive = Paint()
      ..color = sliderTheme.inactiveTrackColor ?? Ui.track;
    final n = math.max(1, ((rect.width + gap) / (cellWidth + gap)).floor());
    final step = rect.width / n;
    final w = step - gap;
    for (var i = 0; i < n; i++) {
      final x = rect.left + i * step;
      final filled = x + w / 2 <= thumbCenter.dx;
      context.canvas.drawRect(
        Rect.fromLTWH(x, rect.top, w, rect.height),
        filled ? active : inactive,
      );
    }
  }
}

/// A small upright bar for slider thumbs (square, never round).
class BarThumbShape extends SliderComponentShape {
  const BarThumbShape({this.size = const Size(8, 18)});
  final Size size;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => size;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas.drawRect(
      Rect.fromCenter(center: center, width: size.width, height: size.height),
      Paint()..color = sliderTheme.thumbColor ?? Ui.accent,
    );
  }
}

/// Determinate progress drawn as cells. Replaces `LinearProgressIndicator`.
class CellProgress extends StatelessWidget {
  const CellProgress({
    super.key,
    required this.value,
    this.color = Ui.blue,
    this.height = 6,
    this.cellWidth = 6,
    this.gap = 2,
    this.track = Ui.track,
  });

  /// 0..1.
  final double value;
  final Color color;
  final double height;
  final double cellWidth;
  final double gap;
  final Color track;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(
      painter: _CellPainter(
        value.clamp(0.0, 1.0),
        color,
        track,
        cellWidth,
        gap,
      ),
    ),
  );
}

class _CellPainter extends CustomPainter {
  _CellPainter(this.value, this.color, this.track, this.cell, this.gap);
  final double value;
  final Color color;
  final Color track;
  final double cell;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final n = math.max(1, ((size.width + gap) / (cell + gap)).floor());
    final step = size.width / n;
    final w = step - gap;
    final filled = (value * n).round();
    final on = Paint()..color = color;
    final off = Paint()..color = track;
    for (var i = 0; i < n; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * step, 0, w, size.height),
        i < filled ? on : off,
      );
    }
  }

  @override
  bool shouldRepaint(_CellPainter o) =>
      o.value != value || o.color != color || o.track != track;
}

/// Pink corner brackets drawn over a tile that is hovered or focused.
class CornerBrackets extends StatelessWidget {
  const CornerBrackets({
    super.key,
    required this.child,
    required this.active,
    this.color = Ui.accent,
    this.leg = 14,
  });

  final Widget child;
  final bool active;
  final Color color;
  final double leg;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      if (active)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _BracketPainter(color, leg)),
          ),
        ),
    ],
  );
}

class _BracketPainter extends CustomPainter {
  _BracketPainter(this.color, this.leg);
  final Color color;
  final double leg;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const inset = 3.5;
    final r = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final path = Path()
      ..moveTo(r.left, r.top + leg)
      ..lineTo(r.left, r.top)
      ..lineTo(r.left + leg, r.top)
      ..moveTo(r.right - leg, r.bottom)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.right, r.bottom - leg);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_BracketPainter o) => o.color != color || o.leg != leg;
}

/// A diagonal pink/black warning stripe.
class HazardStrip extends StatelessWidget {
  const HazardStrip({super.key, this.height = 6, this.width});
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: width ?? double.infinity,
    child: CustomPaint(painter: _HazardPainter()),
  );
}

class _HazardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0B0D10),
    );
    final p = Paint()..color = Ui.accent;
    final step = size.height * 2;
    for (var x = -size.height; x < size.width + size.height; x += step) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + size.height, 0)
        ..lineTo(x + size.height * 2, 0)
        ..lineTo(x + size.height, size.height)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_HazardPainter o) => false;
}

/// Two-state bar switch: [ OFF | ON ]. The active half is filled blue.
class InstrumentSwitch extends StatelessWidget {
  const InstrumentSwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;
    Widget half(String label, bool on, bool active) => Container(
      width: 36,
      height: 24,
      alignment: Alignment.center,
      color: active ? (on ? Ui.blue : Ui.track) : Colors.transparent,
      child: Text(
        label,
        style: style.copyWith(
          color: active ? (on ? Ui.onAccent : Ui.text) : Ui.muted,
        ),
      ),
    );
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged!(!value) : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border.all(color: Ui.outline)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [half('OFF', false, !value), half('ON', true, value)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text with an eroded, "distressed" edge: a fine speckle is cut out of the
/// glyphs. Used once per screen (the show title). Falls back to plain text if
/// the noise image cannot be built.
class ErodedText extends StatelessWidget {
  const ErodedText(this.data, {super.key, required this.style, this.maxLines});

  final String data;
  final TextStyle style;
  final int? maxLines;

  static ui.Image? _noise;

  static ui.Image? _buildNoise() {
    if (_noise != null) return _noise;
    try {
      const size = 256;
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      c.drawRect(
        Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        Paint()..color = Colors.white,
      );
      final r = math.Random(4);
      final cut = Paint()
        ..color = Colors.black
        ..blendMode = BlendMode.clear;
      for (var i = 0; i < 380; i++) {
        final w = 0.7 + r.nextDouble() * 1.3;
        c.drawRect(
          Rect.fromLTWH(
            r.nextDouble() * size,
            r.nextDouble() * size,
            w,
            w * (0.6 + r.nextDouble()),
          ),
          cut,
        );
      }
      _noise = rec.endRecording().toImageSync(size, size);
    } catch (_) {
      _noise = null;
    }
    return _noise;
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(
      data,
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
    final noise = _buildNoise();
    if (noise == null) return text;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => ui.ImageShader(
        noise,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      ),
      child: text,
    );
  }
}

/// A row with a title on the left and an [InstrumentSwitch] on the right;
/// the whole row toggles.
class InstrumentSwitchTile extends StatelessWidget {
  const InstrumentSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Ui.muted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IgnorePointer(
              child: InstrumentSwitch(value: value, onChanged: onChanged),
            ),
          ],
        ),
      ),
    );
  }
}
