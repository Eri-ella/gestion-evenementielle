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
    const cellSize = 96.0;
    final columns = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;
    final palettes = [
      [AppTheme.background, AppTheme.primary, AppTheme.accent],
      [AppTheme.background, AppTheme.success, AppTheme.accent],
      [AppTheme.softPrimary, AppTheme.primary, AppTheme.success],
      [AppTheme.background, AppTheme.text, AppTheme.primary],
    ];
    final palette = palettes[eventId.abs() % palettes.length];

    canvas.drawRect(Offset.zero & size, Paint()..color = palette[0]);

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final rect = Rect.fromLTWH(
          column * cellSize,
          row * cellSize,
          cellSize,
          cellSize,
        );
        final variant = random.nextInt(5);
        final color = palette[1 + (variant % 2)];

        canvas.drawRect(
          rect.deflate(2),
          Paint()..color = color.withValues(alpha: 0.82),
        );

        _drawLeaf(
          canvas,
          rect.deflate(16),
          palette[0],
          palette[1],
          variant.isEven,
        );
      }
    }
  }

  void _drawLeaf(
    Canvas canvas,
    Rect rect,
    Color color,
    Color veinColor,
    bool mirrored,
  ) {
    final left = mirrored ? rect.right : rect.left;
    final right = mirrored ? rect.left : rect.right;
    final path = Path()
      ..moveTo(left, rect.bottom)
      ..quadraticBezierTo(left, rect.top, right, rect.top)
      ..quadraticBezierTo(right, rect.bottom, left, rect.bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);

    final vein = Paint()
      ..color = veinColor.withValues(alpha: 0.72)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final center = Offset((left + right) / 2, rect.center.dy);
    canvas.drawLine(Offset(left, rect.bottom), Offset(right, rect.top), vein);
    for (var i = 1; i <= 3; i++) {
      final y = rect.top + rect.height * i / 4;
      final x = left + (right - left) * i / 4;
      canvas.drawLine(
        center.translate((x - center.dx) * 0.18, y - center.dy),
        Offset(x, y),
        vein,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LeafPatternPainter oldDelegate) =>
      oldDelegate.eventId != eventId;
}
