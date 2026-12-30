import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnimatedSuccessEmblem extends StatefulWidget {
  final double size;
  final Color outerColor;
  final Color innerColor;
  final Color checkColor;

  const AnimatedSuccessEmblem({
    super.key,
    this.size = 112,
    this.outerColor = const Color(0xFFDFEBD7),
    this.innerColor = const Color(0xFF395644),
    this.checkColor = Colors.white,
  });

  @override
  State<AnimatedSuccessEmblem> createState() => _AnimatedSuccessEmblemState();
}

class _AnimatedSuccessEmblemState extends State<AnimatedSuccessEmblem>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;

  late final Animation<double> _circleScale;
  late final Animation<double> _checkProgress;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _circleScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _checkProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size.w;
    final innerSize = s * 0.68;

    return SizedBox(
      width: s * 1.22,
      height: s * 1.22,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft breathing outer ripple
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) {
              final t = _pulseController.value;
              final scale = 0.78 + (t * 0.38);
              final opacity = (1.0 - t).clamp(0.0, 1.0) * 0.45;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: s,
                  height: s,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.outerColor.withValues(alpha: opacity),
                    border: Border.all(
                      color: widget.innerColor.withValues(alpha: opacity * 0.5),
                      width: 1.2,
                    ),
                  ),
                ),
              );
            },
          ),

          // Static soft halo + elastic core circle
          ScaleTransition(
            scale: _circleScale,
            child: Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                color: widget.outerColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: innerSize,
                  height: innerSize,
                  decoration: BoxDecoration(
                    color: widget.innerColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.innerColor.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: AnimatedBuilder(
                    animation: _checkProgress,
                    builder: (_, __) => CustomPaint(
                      painter: _CheckmarkPainter(
                        progress: _checkProgress.value,
                        color: widget.checkColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _CheckmarkPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);

    for (final metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
