import 'package:flutter/material.dart';

class ZemyoraBackgroundWidget extends StatelessWidget {
  final Widget child;

  const ZemyoraBackgroundWidget({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAF7),
      ),
      child: Stack(
        children: [
          // Top-left soft sage glow
          Positioned(
            top: -120,
            left: -100,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFB7D69F).withValues(alpha: 0.72),
                    const Color(0xFFD9E9CC).withValues(alpha: 0.35),
                    const Color(0xFFF9FAF7).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          // Bottom-right soft sage-lime glow
          Positioned(
            bottom: -140,
            right: -110,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFCDE0B4).withValues(alpha: 0.65),
                    const Color(0xFFE5EFD8).withValues(alpha: 0.3),
                    const Color(0xFFF9FAF7).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          // Soft bottom-left warm tint
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFE6EFD9).withValues(alpha: 0.5),
                    const Color(0xFFF9FAF7).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}
