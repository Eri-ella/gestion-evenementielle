import 'dart:math' as math;

import 'package:evenement_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class LeafPattern extends StatelessWidget {
  const LeafPattern({super.key, required this.eventId});

  final int eventId;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LeafPatternPainter(eventId: eventId),
      child: const SizedBox.expand(),
    );
  }
}

class _LeafPatternPainter extends CustomPainter {
  const _LeafPatternPainter({required this.eventId});

  final int eventId;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(eventId == 0 ? 1 : eventId);
    const cellSize = 52.0;
    final columns = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;

    canvas.drawRect(Offset.zero & size, Paint()..color = AppTheme.softPrimary);

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final rect = Rect.fromLTWH(
          column * cellSize,
          row * cellSize,
          cellSize,
          cellSize,
        );
        final variant = random.nextInt(5);
        final color = [
          AppTheme.primary,
          AppTheme.accent,
          AppTheme.success,
          AppTheme.text,
          AppTheme.background,
        ][variant];

        canvas.drawRect(
          rect.deflate(2),
          Paint()..color = color.withValues(alpha: 0.92),
        );

        if (variant.isEven) {
          _drawLeaf(
            canvas,
            rect.deflate(9),
            color == AppTheme.text ? AppTheme.accent : AppTheme.background,
          );
        } else {
          _drawTriangles(
            canvas,
            rect.deflate(7),
            color == AppTheme.accent ? AppTheme.text : AppTheme.softPrimary,
          );
        }
      }
    }
  }

  void _drawLeaf(Canvas canvas, Rect rect, Color color) {
    final path = Path()
      ..moveTo(rect.left, rect.bottom)
      ..quadraticBezierTo(rect.left, rect.top, rect.right, rect.top)
      ..quadraticBezierTo(rect.right, rect.bottom, rect.left, rect.bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);

    final vein = Paint()
      ..color = AppTheme.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(rect.bottomLeft, rect.topRight, vein);
  }

  void _drawTriangles(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.left, rect.bottom)
      ..close();
    canvas.drawPath(path, paint);

    final second = Path()
      ..moveTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..close();
    canvas.drawPath(second, Paint()..color = AppTheme.success);
  }

  @override
  bool shouldRepaint(covariant _LeafPatternPainter oldDelegate) =>
      oldDelegate.eventId != eventId;
}
