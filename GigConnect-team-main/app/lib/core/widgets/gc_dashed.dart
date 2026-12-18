import 'package:flutter/material.dart';

import '../theme/tokens.g.dart';

/// The dashed outline of design/ui-rules.md ("Sizes the reference adds"): 1.5 px in the
/// placeholder colour, for an "Add" chip or an empty slot in a list.
class GcDashedBorder extends StatelessWidget {
  const GcDashedBorder({super.key, required this.child, required this.radius});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _DashedBorderPainter(radius), child: child);
}

/// The dashed divider above a receipt's total (UI-07).
class GcDashedLine extends StatelessWidget {
  const GcDashedLine({super.key, this.color = GcColors.placeholder});
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedLinePainter(color),
    child: const SizedBox(height: _stroke, width: double.infinity),
  );
}

const _stroke = 1.5;
const _dash = 4.0;
const _gap = 4.0;

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = GcColors.placeholder
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_stroke / 2),
          Radius.circular(radius),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.radius != radius;
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _stroke;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += _dash + _gap) {
      canvas.drawLine(Offset(x, y), Offset(x + _dash, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
