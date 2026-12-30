import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_logo_widget.dart';

class VerificationPendingParams {
  final String? message;
  final String? verificationStatus;
  final bool isYogaFlow;
  final bool isWellnessFlow;

  const VerificationPendingParams({
    this.message,
    this.verificationStatus,
    this.isYogaFlow = false,
    this.isWellnessFlow = false,
  });
}

class VerificationPendingScreen extends StatefulWidget {
  static const routeName = '/VerificationPendingScreen';

  final VerificationPendingParams params;

  const VerificationPendingScreen({
    super.key,
    this.params = const VerificationPendingParams(),
  });

  @override
  State<VerificationPendingScreen> createState() =>
      _VerificationPendingScreenState();
}

class _VerificationPendingScreenState extends State<VerificationPendingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _orbitController;
  late final AnimationController _entranceController;

  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _emblemScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _headerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );

    _emblemScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.12, 0.65, curve: Curves.easeOutBack),
      ),
    );

    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.3, 0.75, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.48, 1.0, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.48, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _orbitController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statusText =
        (widget.params.verificationStatus ?? 'PENDING').toUpperCase();
    final descriptionText = (widget.params.message != null &&
            widget.params.message!.trim().isNotEmpty)
        ? widget.params.message!.trim()
        : 'Your doctor profile and credentials are being carefully reviewed by our clinical verification team.';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F1),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Soft ambient sage + warm gold luxury backdrop
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.8, -0.95),
                    radius: 1.1,
                    colors: [
                      Color(0xFFD5E5CB),
                      Color(0x99E6F0DF),
                      Color(0x00F7F7F1),
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.75, -0.25),
                    radius: 0.9,
                    colors: [
                      Color(0x28D4B06A),
                      Color(0x00F7F7F1),
                    ],
                    stops: [0.0, 1.0],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            SizedBox(height: 24.h),

                            // Logo
                            FadeTransition(
                              opacity: _headerFade,
                              child: SlideTransition(
                                position: _headerSlide,
                                child: const ZemyoraLogoWidget(
                                  size: 62,
                                  color: Color(0xFFB58E4E),
                                ),
                              ),
                            ),
                            SizedBox(height: 26.h),

                            // Animated pulsing + orbiting luxury emblem
                            ScaleTransition(
                              scale: _emblemScale,
                              child: SizedBox(
                                width: 152.w,
                                height: 152.w,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Breathing outer halo 1
                                    AnimatedBuilder(
                                      animation: _pulseController,
                                      builder: (_, __) {
                                        final t = _pulseController.value;
                                        final scale = 0.72 + (t * 0.45);
                                        final opacity =
                                            (1.0 - t).clamp(0.0, 1.0) * 0.38;
                                        return Transform.scale(
                                          scale: scale,
                                          child: Container(
                                            width: 130.w,
                                            height: 130.w,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: const Color(0xFFB58E4E)
                                                    .withValues(alpha: opacity),
                                                width: 1.6,
                                              ),
                                              color: const Color(0xFFEBD9B4)
                                                  .withValues(
                                                      alpha: opacity * 0.35),
                                            ),
                                          ),
                                        );
                                      },
                                    ),

                                    // Breathing outer halo 2 (phase-shifted)
                                    AnimatedBuilder(
                                      animation: _pulseController,
                                      builder: (_, __) {
                                        final t =
                                            (_pulseController.value + 0.5) %
                                                1.0;
                                        final scale = 0.72 + (t * 0.45);
                                        final opacity =
                                            (1.0 - t).clamp(0.0, 1.0) * 0.32;
                                        return Transform.scale(
                                          scale: scale,
                                          child: Container(
                                            width: 130.w,
                                            height: 130.w,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: const Color(0xFF395644)
                                                    .withValues(alpha: opacity),
                                                width: 1.2,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),

                                    // Rotating gold orbital arc
                                    AnimatedBuilder(
                                      animation: _orbitController,
                                      builder: (_, child) => Transform.rotate(
                                        angle: _orbitController.value *
                                            2 *
                                            math.pi,
                                        child: child,
                                      ),
                                      child: CustomPaint(
                                        size: Size(116.w, 116.w),
                                        painter: _GoldOrbitPainter(),
                                      ),
                                    ),

                                    // Core forest-green & antique-gold medallion
                                    Container(
                                      width: 86.w,
                                      height: 86.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFF284636),
                                            Color(0xFF1A3124),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: const Color(0xFFD5B474),
                                          width: 2.2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF1F3629)
                                                .withValues(alpha: 0.28),
                                            blurRadius: 22,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.verified_user_outlined,
                                        size: 38.sp,
                                        color: const Color(0xFFEBD29F),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // Animated status pill + title + message
                            FadeTransition(
                              opacity: _textFade,
                              child: SlideTransition(
                                position: _textSlide,
                                child: Column(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 7.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFCF6EA),
                                        borderRadius:
                                            BorderRadius.circular(24.r),
                                        border: Border.all(
                                          color: const Color(0xFFE3CEA8),
                                          width: 1,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFB58E4E)
                                                .withValues(alpha: 0.12),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AnimatedBuilder(
                                            animation: _pulseController,
                                            builder: (_, __) {
                                              final alpha = 0.4 +
                                                  0.6 *
                                                      (0.5 +
                                                          0.5 *
                                                              math.sin(
                                                                _pulseController
                                                                        .value *
                                                                    2 *
                                                                    math.pi,
                                                              ));
                                              return Container(
                                                width: 8.w,
                                                height: 8.w,
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFB58E4E)
                                                      .withValues(alpha: alpha),
                                                  shape: BoxShape.circle,
                                                ),
                                              );
                                            },
                                          ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            statusText == 'PENDING'
                                                ? 'UNDER REVIEW'
                                                : statusText,
                                            style: TextStyle(
                                              fontSize: 10.5.sp,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.1,
                                              color: const Color(0xFF8C6324),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'Account verification\npending',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 25.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1A241E),
                                        height: 1.22,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    SizedBox(height: 10.h),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 6.w),
                                      child: Text(
                                        descriptionText,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF5F6B64),
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 24.h),

                            // Verification timeline card
                            FadeTransition(
                              opacity: _cardFade,
                              child: SlideTransition(
                                position: _cardSlide,
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(18.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(
                                      color: const Color(0xFFE4EAE1),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF1F3629)
                                            .withValues(alpha: 0.05),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Verification progress',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 14.h),
                                      _TimelineStep(
                                        title: 'Profile & credentials submitted',
                                        subtitle:
                                            'Registration details received',
                                        state: _StepState.done,
                                        showLine: true,
                                      ),
                                      _TimelineStep(
                                        title: 'Clinical & admin verification',
                                        subtitle:
                                            'Reviewing medical registration',
                                        state: _StepState.active,
                                        showLine: true,
                                      ),
                                      _TimelineStep(
                                        title: 'Doctor dashboard unlocked',
                                        subtitle:
                                            'Start accepting consultations',
                                        state: _StepState.upcoming,
                                        showLine: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 8.h),
                    Text(
                      'Once approved, sign in with your mobile number to continue.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: const Color(0xFF707B74),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraPrimaryButton(
                      text: 'Back to login',
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          OtpLoginScreen.routeName,
                          (route) => false,
                        );
                      },
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, active, upcoming }

class _TimelineStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final _StepState state;
  final bool showLine;

  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.state,
    required this.showLine,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepState.done;
    final isActive = state == _StepState.active;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? const Color(0xFF395644)
                    : isActive
                        ? const Color(0xFFFCF6EA)
                        : const Color(0xFFF3F6F1),
                border: Border.all(
                  color: isDone
                      ? const Color(0xFF395644)
                      : isActive
                          ? const Color(0xFFB58E4E)
                          : const Color(0xFFD2DBD0),
                  width: 1.6,
                ),
              ),
              child: isDone
                  ? Icon(
                      Icons.check_rounded,
                      size: 14.sp,
                      color: Colors.white,
                    )
                  : isActive
                      ? Center(
                          child: Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: const BoxDecoration(
                              color: Color(0xFFB58E4E),
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
            ),
            if (showLine)
              Container(
                width: 1.5,
                height: 28.h,
                color: isDone
                    ? const Color(0xFF395644).withValues(alpha: 0.35)
                    : const Color(0xFFE3E9E1),
              ),
          ],
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: showLine ? 12.h : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight:
                              isActive || isDone ? FontWeight.w700 : FontWeight.w500,
                          color: isActive || isDone
                              ? const Color(0xFF1E2421)
                              : const Color(0xFF7D8781),
                        ),
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCF6EA),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          'In progress',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF9C722D),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: const Color(0xFF7B837E),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GoldOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final trackPaint = Paint()
      ..color = const Color(0xFFB58E4E).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = const Color(0xFFB58E4E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 0.55,
      false,
      arcPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.55,
      math.pi * 0.25,
      false,
      arcPaint..color = const Color(0xFF395644).withValues(alpha: 0.55),
    );

    final dotOffset = Offset(
      center.dx + radius * math.cos(-math.pi / 2 + math.pi * 0.55),
      center.dy + radius * math.sin(-math.pi / 2 + math.pi * 0.55),
    );
    canvas.drawCircle(
      dotOffset,
      3.4,
      Paint()..color = const Color(0xFFB58E4E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
