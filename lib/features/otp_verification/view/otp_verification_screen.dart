import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/otp_verification/view_model/otp_verification_view_model.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

class OtpVerificationParams {
  final String countryCode;
  final String phoneNumber;

  const OtpVerificationParams({
    this.countryCode = '+91',
    this.phoneNumber = '',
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
      phoneNumber: widget.params.phoneNumber,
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
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: ZemyoraBackgroundWidget(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 16.h),
                  // Top bar with circular back button and centered title
                  SizedBox(
                    height: 44.h,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.chevron_left,
                                size: 22.sp,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          'Verification',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 44.h),
                  // Soft sage circular lock icon badge
                  Container(
                    width: 72.w,
                    height: 72.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDFECDB),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 30.sp,
                      color: const Color(0xFF395644),
                    ),
                  ),
                  SizedBox(height: 26.h),
                  Text(
                    'Enter verification code',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Consumer<OtpVerificationViewModel>(
                    builder: (context, viewModel, _) {
                      return Text(
                        'Sent to ${viewModel.maskedPhone}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF7B837E),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 30.h),
                  // OTP digit boxes
                  Consumer<OtpVerificationViewModel>(
                    builder: (context, viewModel, _) {
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              OtpVerificationViewModel.otpLength,
                              (index) {
                                final isFocused =
                                    viewModel.focusNodes[index].hasFocus;
                                return Container(
                                  width: 56.w,
                                  height: 60.h,
                                  margin:
                                      EdgeInsets.symmetric(horizontal: 6.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: isFocused
                                          ? const Color(0xFF395644)
                                          : const Color(0xFFE7ECE6),
                                      width: isFocused ? 1.5 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.03),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: TextField(
                                      controller: viewModel.controllers[index],
                                      focusNode: viewModel.focusNodes[index],
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      cursorColor: const Color(0xFF395644),
                                      cursorWidth: 2,
                                      cursorHeight: 22.h,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(
                                          OtpVerificationViewModel.otpLength,
                                        ),
                                      ],
                                      onChanged: (value) =>
                                          viewModel.onDigitChanged(
                                        index,
                                        value,
                                      ),
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: isFocused ? '' : '–',
                                        hintStyle: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF9EA6A1),
                                        ),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          if (viewModel.errorMessage != null) ...[
                            SizedBox(height: 10.h),
                            Text(
                              viewModel.errorMessage!,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: const Color(0xFFD64545),
                              ),
                            ),
                          ],
                          SizedBox(height: 22.h),
                          GestureDetector(
                            onTap: viewModel.canResend
                                ? () => viewModel.resendCode(context)
                                : null,
                            child: Text(
                              viewModel.canResend
                                  ? 'Resend code'
                                  : 'Resend code in ${viewModel.formattedCountdown}',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: viewModel.canResend
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: viewModel.canResend
                                    ? const Color(0xFF395644)
                                    : const Color(0xFF7B837E),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 30.h),
                  // Verify & sign in button
                  Consumer<OtpVerificationViewModel>(
                    builder: (context, viewModel, _) {
                      return SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          onPressed: () => viewModel.verifyAndSignIn(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF395644),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26.r),
                            ),
                          ),
                          child: Text(
                            'Verify & sign in',
                            style: TextStyle(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 22.h),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      'Change phone number',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                  ),
                  SizedBox(height: 28.h),
                  GestureDetector(
                    onTap: () => _viewModel.openCreateProfile(context),
                    child: Text(
                      'Create profile',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
