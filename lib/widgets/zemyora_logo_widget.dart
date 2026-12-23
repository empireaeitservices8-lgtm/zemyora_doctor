import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ZemyoraLogoWidget extends StatelessWidget {
  final double size;
  final Color color;

  const ZemyoraLogoWidget({
    super.key,
    this.size = 76,
    this.color = const Color(0xFFC49E5B),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.w,
      height: size.w,
      child: CustomPaint(
        painter: _ZemyoraLogoPainter(color: color),
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(left: (size * 0.06).w, top: (size * 0.02).h),
            child: Text(
              'Z',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: (size * 0.56).sp,
                fontWeight: FontWeight.w400,
                color: color,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZemyoraLogoPainter extends CustomPainter {
  final Color color;

  _ZemyoraLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.54, size.height * 0.5);
    final radius = size.width * 0.41;

    final arcPaint = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round;

    // Outer delicate botanical ring (open slightly on the top-left for the leaves)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.62,
      math.pi * 1.48,
      false,
      arcPaint,
    );

    // Subtle secondary inner arc
    final innerArcPaint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.012
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.88),
      -math.pi * 0.45,
      math.pi * 1.15,
      false,
      innerArcPaint,
    );

    // Botanical stem on the left
    final stemPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round;

    final stemPath = Path()
      ..moveTo(size.width * 0.25, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.14,
        size.height * 0.48,
        size.width * 0.28,
        size.height * 0.16,
      );
    canvas.drawPath(stemPath, stemPaint);

    // Draw small delicate leaves along the left stem
    _drawLeaf(
      canvas,
      Offset(size.width * 0.19, size.height * 0.58),
      -2.3,
      size.width * 0.14,
      color,
    );
    _drawLeaf(
      canvas,
      Offset(size.width * 0.18, size.height * 0.41),
      -2.0,
      size.width * 0.15,
      color,
    );
    _drawLeaf(
      canvas,
      Offset(size.width * 0.22, size.height * 0.26),
      -1.6,
      size.width * 0.13,
      color,
    );
    _drawLeaf(
      canvas,
      Offset(size.width * 0.24, size.height * 0.46),
      -0.6,
      size.width * 0.11,
      color,
    );
  }

  void _drawLeaf(
    Canvas canvas,
    Offset origin,
    double angle,
    double length,
    Color color,
  ) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);

    final leafPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.5, -length * 0.35, length, 0)
      ..quadraticBezierTo(length * 0.5, length * 0.35, 0, 0);

    canvas.drawPath(path, leafPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZemyoraLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
