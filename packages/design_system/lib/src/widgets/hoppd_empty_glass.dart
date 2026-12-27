import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:flutter/material.dart';

/// The empty glass used when there is nothing to show.
class HoppdEmptyGlass extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: 72,
        height: 72,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: CustomPaint(painter: _EmptyGlassPainter(color: colors.text)),
        ),
      ),
    );
  }
}

class _EmptyGlassPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.32, size.height * 0.22)
      ..lineTo(size.width * 0.68, size.height * 0.22)
      ..lineTo(size.width * 0.62, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.61,
        size.height * 0.84,
        size.width * 0.54,
        size.height * 0.84,
      )
      ..lineTo(size.width * 0.46, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.39,
        size.height * 0.84,
        size.width * 0.38,
        size.height * 0.78,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EmptyGlassPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
