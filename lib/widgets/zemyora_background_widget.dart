import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ZemyoraBackgroundWidget extends StatelessWidget {
  final Widget child;

  const ZemyoraBackgroundWidget({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFC5DDA9), // Soft herbal sage top-left
            Color(0xFFE7F0DC), // Pale botanical mid-upper
            Color(0xFFF6F8F2), // Soft ivory center
            Color(0xFFE9F1DA), // Soft warm sage-lime lower
            Color(0xFFDCEAC5), // Botanical sage bottom-right
          ],
          stops: [0.0, 0.28, 0.55, 0.80, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top-right bright warm ivory glow (matches the light upper-right corner)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(1.05, -0.95),
                radius: 1.15,
                colors: [
                  Color(0xFFFDFDFB),
                  Color(0xCCFDFDFB),
                  Color(0x00FDFDFB),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          // Top-left soft sage botanical wash
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.95, -0.95),
                radius: 0.95,
                colors: [
                  Color(0xCCAFD196),
                  Color(0x66C7E0B1),
                  Color(0x00C7E0B1),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // Bottom-right warm lime-sage glow
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.9, 0.95),
                radius: 1.0,
                colors: [
                  Color(0xB3D3E5B8),
                  Color(0x4DE2EED0),
                  Color(0x00E2EED0),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
      ),
    );
  }
}
