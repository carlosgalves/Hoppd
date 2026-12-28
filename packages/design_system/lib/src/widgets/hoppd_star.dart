import 'dart:math' as math;

import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:flutter/material.dart';

enum HoppdStarFill { empty, half, full }

/// One star: empty, half or full.
class HoppdStar extends StatelessWidget {
  const new({required this.fill, required this.size, super.key});

  final HoppdStarFill fill;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarPainter(
          fill: fill,
          fillColor: colors.primary,
          edgeColor: fill == HoppdStarFill.empty ? colors.outline : colors.link,
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.fillColor,
    required this.edgeColor,
  });

  final HoppdStarFill fill;
  final Color fillColor;
  final Color edgeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _starPath(size);
    if (fill == HoppdStarFill.full) {
      canvas.drawPath(path, Paint()..color = fillColor);
    } else if (fill == HoppdStarFill.half) {
      canvas
        ..save()
        ..clipRect(Rect.fromLTWH(0, 0, size.width / 2, size.height))
        ..drawPath(path, Paint()..color = fillColor)
        ..restore();
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = edgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) {
    return fill != oldDelegate.fill ||
        fillColor != oldDelegate.fillColor ||
        edgeColor != oldDelegate.edgeColor;
  }
}

Path _starPath(Size size) {
  final path = Path();
  final center = Offset(size.width / 2, size.height / 2);
  final outer = size.shortestSide / 2 - 1;
  final inner = outer * 0.4;
  for (var i = 0; i < 5; i++) {
    final outerAngle = -math.pi / 2 + i * 2 * math.pi / 5;
    final innerAngle = outerAngle + math.pi / 5;
    final outerPoint = Offset(
      center.dx + outer * math.cos(outerAngle),
      center.dy + outer * math.sin(outerAngle),
    );
    final innerPoint = Offset(
      center.dx + inner * math.cos(innerAngle),
      center.dy + inner * math.sin(innerAngle),
    );
    if (i == 0) {
      path.moveTo(outerPoint.dx, outerPoint.dy);
    } else {
      path.lineTo(outerPoint.dx, outerPoint.dy);
    }
    path.lineTo(innerPoint.dx, innerPoint.dy);
  }
  path.close();
  return path;
}

/// The nearest half, so that stars follow the number shown.
double hoppdNearestHalf(double value) => (value * 2).round() / 2;

HoppdStarFill hoppdStarFill({required int index, required double score}) {
  final filled = hoppdNearestHalf(score);
  if (filled >= index + 1) {
    return HoppdStarFill.full;
  }
  if (filled >= index + 0.5) {
    return HoppdStarFill.half;
  }
  return HoppdStarFill.empty;
}
