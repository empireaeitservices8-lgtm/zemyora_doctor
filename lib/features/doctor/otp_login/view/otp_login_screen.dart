import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view_model/otp_login_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/zemyora_logo_widget.dart';

class OtpLoginScreen extends StatefulWidget {
  static const routeName = '/OtpLoginScreen';

  const OtpLoginScreen({super.key});

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  late final OtpLoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = OtpLoginViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showCountryCodePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Text(
                  'Select country code',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: OtpLoginViewModel.supportedCountries.length,
                  itemBuilder: (ctx, index) {
                    final country = OtpLoginViewModel.supportedCountries[index];
                    final isSelected =
                        _viewModel.selectedCountry.iso == country.iso;
                    return ListTile(
                      leading: Text(
                        country.flag,
                        style: TextStyle(fontSize: 22.sp),
                      ),
                      title: Text(
                        country.name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      trailing: Text(
                        country.dialCode,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF395644),
                        ),
                      ),
                      onTap: () {
                        _viewModel.selectCountry(country);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F7F1),
          resizeToAvoidBottomInset: true,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Seamless top-left sage wash fading smoothly to warm ivory
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.85, -1.0),
                      radius: 1.05,
                      colors: [
                        Color(0xFFD5E5CB),
                        Color(0x99E6F0DF),
                        Color(0x00F7F7F1),
                      ],
                      stops: [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Consumer<OtpLoginViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(height: 36.h),
                              const ZemyoraLogoWidget(
                                size: 78,
                                color: Color(0xFFB58E4E),
                              ),
                              SizedBox(height: 22.h),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Text(
                                  viewModel.welcomeTitle,
                                  key: ValueKey(viewModel.selectedRole),
                                  style: TextStyle(
                                    fontSize: 25.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Sign in with your mobile number',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF707873),
                                ),
                              ),
                              SizedBox(height: 24.h),

                              // Sign in as role selector (Doctor / Yoga instructor / Wellness coach)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Sign in as',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF283C30),
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECF2E7),
                                  borderRadius: BorderRadius.circular(18.r),
                                  border: Border.all(
                                    color: const Color(0xFFDCE5D8),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _RoleSegmentButton(
                                        label: 'Doctor',
                                        isSelected: viewModel.selectedRole ==
                                            LoginRole.doctor,
                                        iconBuilder: (color) => Icon(
                                          Icons.verified_user_outlined,
                                          size: 20.sp,
                                          color: color,
                                        ),
                                        onTap: () => viewModel
                                            .selectRole(LoginRole.doctor),
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: _RoleSegmentButton(
                                        label: 'Yoga instructor',
                                        isSelected: viewModel.selectedRole ==
                                            LoginRole.yogaInstructor,
                                        iconBuilder: (color) => Icon(
                                          Icons.person_outline_rounded,
                                          size: 20.sp,
                                          color: color,
                                        ),
                                        onTap: () => viewModel.selectRole(
                                          LoginRole.yogaInstructor,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: _RoleSegmentButton(
                                        label: 'Wellness coach',
                                        isSelected: viewModel.selectedRole ==
                                            LoginRole.wellnessCoach,
                                        iconBuilder: (color) => Icon(
                                          Icons.eco_outlined,
                                          size: 20.sp,
                                          color: color,
                                        ),
                                        onTap: () => viewModel.selectRole(
                                          LoginRole.wellnessCoach,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 22.h),

                              // Two-column Country code + Mobile number inputs
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 108.w,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Country code',
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        GestureDetector(
                                          onTap: () =>
                                              _showCountryCodePicker(context),
                                          child: Container(
                                            height: 50.h,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10.w,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(14.r),
                                              border: Border.all(
                                                color: const Color(0xFFE5EAE4),
                                                width: 1,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.025),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  viewModel
                                                      .selectedCountry.flag,
                                                  style: TextStyle(
                                                    fontSize: 17.sp,
                                                  ),
                                                ),
                                                Text(
                                                  viewModel.countryCode,
                                                  style: TextStyle(
                                                    fontSize: 13.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        const Color(0xFF1E2421),
                                                  ),
                                                ),
                                                Icon(
                                                  Icons
                                                      .keyboard_arrow_down_rounded,
                                                  size: 18.sp,
                                                  color:
                                                      const Color(0xFF5D6660),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: CustomTextField(
                                      padding: EdgeInsets.zero,
                                      label: 'Mobile number',
                                      labelStyle: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1E2421),
                                      ),
                                      hint: 'Enter phone number',
                                      controller: viewModel.phoneController,
                                      kbType: TextInputType.phone,
                                      borderRadius: 14.r,
                                      enabledBorderColor:
                                          viewModel.errorMessage != null
                                              ? const Color(0xFFD64545)
                                              : const Color(0xFFE5EAE4),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
                                      onChanged: viewModel.onPhoneChanged,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 18.h),

                              // Secure mobile login info box
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECF2E7),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_outline_rounded,
                                      size: 20.sp,
                                      color: const Color(0xFF395644),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Secure mobile login',
                                            style: TextStyle(
                                              fontSize: 12.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF283C30),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            'We will send a one-time code to your mobile.',
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF5C6B61),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24.h),
                            ],
                          ),
                        ),
                      ),
                      // Sticky bottom Send OTP CTA button
                      Padding(
                        padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52.h,
                          child: ElevatedButton(
                            onPressed: viewModel.isLoading
                                ? null
                                : () => viewModel.sendOtp(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF395644),
                              disabledBackgroundColor: const Color(0xFF395644)
                                  .withValues(alpha: 0.65),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26.r),
                              ),
                            ),
                            child: viewModel.isLoading
                                ? SizedBox(
                                    width: 22.w,
                                    height: 22.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'Send OTP',
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleSegmentButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Widget Function(Color color) iconBuilder;
  final VoidCallback onTap;

  const _RoleSegmentButton({
    required this.label,
    required this.isSelected,
    required this.iconBuilder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fgColor = isSelected ? Colors.white : const Color(0xFF283C30);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 60.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF395644) : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconBuilder(fgColor),
            SizedBox(height: 5.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StethoscopeIconPainter extends CustomPainter {
  final Color color;

  const _StethoscopeIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    final uPath = Path()
      ..moveTo(w * 0.2, h * 0.14)
      ..lineTo(w * 0.14, h * 0.14)
      ..lineTo(w * 0.14, h * 0.42)
      ..cubicTo(
        w * 0.14,
        h * 0.66,
        w * 0.56,
        h * 0.66,
        w * 0.56,
        h * 0.42,
      )
      ..lineTo(w * 0.56, h * 0.14)
      ..lineTo(w * 0.5, h * 0.14);
    canvas.drawPath(uPath, paint);

    final stemPath = Path()
      ..moveTo(w * 0.35, h * 0.60)
      ..cubicTo(
        w * 0.35,
        h * 0.90,
        w * 0.80,
        h * 0.90,
        w * 0.80,
        h * 0.58,
      );
    canvas.drawPath(stemPath, paint);

    canvas.drawCircle(Offset(w * 0.80, h * 0.47), w * 0.11, paint);
  }

  @override
  bool shouldRepaint(covariant _StethoscopeIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
