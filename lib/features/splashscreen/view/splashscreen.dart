import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/splashscreen/view_model/splash_view_model.dart';
import 'package:zemyora_doctor/widgets/zemyora_logo_widget.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = '/SplashScreen';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final SplashViewModel _splashViewModel;

  @override
  void initState() {
    super.initState();
    _splashViewModel = SplashViewModel();
  }

  @override
  void dispose() {
    _splashViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _splashViewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Herbal muted sage backdrop (swap with Image.asset when splash photo is added)
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF9BAA9E),
                      Color(0xFF8C978A),
                      Color(0xFF7D8576),
                      Color(0xFF8C9588),
                    ],
                    stops: [0.0, 0.38, 0.72, 1.0],
                  ),
                ),
              ),
              // Subtle warm ayurvedic oil glow in center
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.08, 0.08),
                      radius: 0.78,
                      colors: [
                        const Color(0xFFD1BE78).withValues(alpha: 0.28),
                        const Color(0xFF6B776B).withValues(alpha: 0.15),
                        const Color(0xFF3E4B41).withValues(alpha: 0.22),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      const ZemyoraLogoWidget(
                        size: 96,
                        color: Color(0xFFC8A055),
                      ),
                      SizedBox(height: 18.h),
                      Text(
                        'zemyora',
                        style: TextStyle(
                          fontSize: 38.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          height: 1.05,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'DOCTOR',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD6AE63),
                          letterSpacing: 3.0,
                        ),
                      ),
                      SizedBox(height: 44.h),
                      Text(
                        'Your practice, connected.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Ayurveda consultations and patient care.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      const Spacer(flex: 3),
                      Consumer<SplashViewModel>(
                        builder: (context, viewModel, _) {
                          return SizedBox(
                            width: double.infinity,
                            height: 54.h,
                            child: ElevatedButton(
                              onPressed: () => viewModel.onGetStarted(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF6F4EE),
                                foregroundColor: const Color(0xFF1F2B24),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28.r),
                                ),
                              ),
                              child: Text(
                                'Get started',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1F2B24),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 36.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
