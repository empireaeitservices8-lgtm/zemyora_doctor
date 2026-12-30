import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view_model/otp_login_view_model.dart';
import 'package:zemyora_doctor/features/doctor/otp_verification/view_model/otp_verification_view_model.dart';

class OtpVerificationParams {
  final String countryCode;
  final String countryIso;
  final String phoneNumber;
  final bool alreadyRegistered;
  final String? otpHint;
  final LoginRole role;

  const OtpVerificationParams({
    this.countryCode = '+91',
    this.countryIso = 'IN',
    this.phoneNumber = '',
    this.alreadyRegistered = false,
    this.otpHint,
    this.role = LoginRole.doctor,
  });
}

class OtpVerificationScreen extends StatefulWidget {
  static const routeName = '/OtpVerificationScreen';

  final OtpVerificationParams params;

  const OtpVerificationScreen({
    super.key,
    this.params = const OtpVerificationParams(),
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late final OtpVerificationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = OtpVerificationViewModel(
      countryCode: widget.params.countryCode,
      countryIso: widget.params.countryIso,
      phoneNumber: widget.params.phoneNumber,
      alreadyRegistered: widget.params.alreadyRegistered,
      role: widget.params.role,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
              // Seamless top-left sage wash fading smoothly to warm ivory (no horizontal seam)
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
                child: Consumer<OtpVerificationViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
                                // Top bar: back chevron + Verify mobile + subtitle
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          top: 2.h,
                                          right: 12.w,
                                          bottom: 6.h,
                                        ),
                                        child: Icon(
                                          Icons.chevron_left_rounded,
                                          size: 26.sp,
                                          color: const Color(0xFF283C30),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Verify mobile',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            'Code sent to ${viewModel.maskedPhone}',
                                            style: TextStyle(
                                              fontSize: 12.5.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 36.h),

                                // Enter 4-digit code label
                                Text(
                                  'Enter 4-digit code',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // 4 equal-width OTP digit boxes
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: List.generate(
                                    OtpVerificationViewModel.otpLength * 2 - 1,
                                    (i) {
                                      if (i.isOdd) {
                                        return SizedBox(width: 14.w);
                                      }
                                      final index = i ~/ 2;
                                      final isFocused =
                                          viewModel.focusNodes[index].hasFocus;
                                      return Expanded(
                                        child: Container(
                                          height: 62.h,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(14.r),
                                            border: Border.all(
                                              color: isFocused
                                                  ? const Color(0xFF395644)
                                                  : const Color(0xFFDCE3DA),
                                              width: isFocused ? 1.5 : 1,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.03),
                                                blurRadius: 8,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: TextField(
                                              controller:
                                                  viewModel.controllers[index],
                                              focusNode:
                                                  viewModel.focusNodes[index],
                                              textAlign: TextAlign.center,
                                              keyboardType:
                                                  TextInputType.number,
                                              cursorColor:
                                                  const Color(0xFF395644),
                                              cursorWidth: 2,
                                              cursorHeight: 22.h,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                                LengthLimitingTextInputFormatter(
                                                  OtpVerificationViewModel
                                                      .otpLength,
                                                ),
                                              ],
                                              onChanged: (value) =>
                                                  viewModel.onDigitChanged(
                                                index,
                                                value,
                                              ),
                                              style: TextStyle(
                                                fontSize: 22.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                              decoration: const InputDecoration(
                                                filled: false,
                                                fillColor: Colors.transparent,
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                                disabledBorder:
                                                    InputBorder.none,
                                                errorBorder: InputBorder.none,
                                                focusedErrorBorder:
                                                    InputBorder.none,
                                                isDense: true,
                                                contentPadding: EdgeInsets.zero,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                if (viewModel.errorMessage != null) ...[
                                  SizedBox(height: 12.h),
                                  Text(
                                    viewModel.errorMessage!,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: const Color(0xFFD64545),
                                    ),
                                  ),
                                ],
                                SizedBox(height: 32.h),

                                // Centered Resend timer
                                Center(
                                  child: GestureDetector(
                                    onTap: viewModel.canResend
                                        ? () => viewModel.resendCode(context)
                                        : null,
                                    child: Text(
                                      viewModel.canResend
                                          ? 'Resend code'
                                          : 'Resend code in ${viewModel.formattedCountdown}',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF284233),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Verify mobile CTA button
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: SizedBox(
                            width: double.infinity,
                            height: 52.h,
                            child: ElevatedButton(
                              onPressed: viewModel.isLoading
                                  ? null
                                  : () => viewModel.verifyAndSignIn(context),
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      'Verify mobile',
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
