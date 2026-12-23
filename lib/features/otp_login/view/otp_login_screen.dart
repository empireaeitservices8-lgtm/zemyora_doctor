import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/otp_login/view_model/otp_login_view_model.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';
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
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 54.h),
                      const ZemyoraLogoWidget(
                        size: 74,
                        color: Color(0xFFC49E5B),
                      ),
                      SizedBox(height: 22.h),
                      Text(
                        'Welcome, doctor',
                        style: TextStyle(
                          fontSize: 25.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Sign in securely with your mobile number',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF707873),
                        ),
                      ),
                      SizedBox(height: 36.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Mobile number',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Consumer<OtpLoginViewModel>(
                        builder: (context, viewModel, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 54.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: viewModel.errorMessage != null
                                        ? const Color(0xFFD64545)
                                        : const Color(0xFFE5EAE4),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.03),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                      ),
                                      child: Text(
                                        viewModel.countryCode,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 24.h,
                                      color: const Color(0xFFE3E7E2),
                                    ),
                                    Expanded(
                                      child: TextField(
                                        controller: viewModel.phoneController,
                                        keyboardType: TextInputType.phone,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(10),
                                        ],
                                        onChanged: viewModel.onPhoneChanged,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF1E2421),
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Enter mobile number',
                                          hintStyle: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFF98A09B),
                                          ),
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(right: 14.w),
                                      child: Icon(
                                        Icons.phone_outlined,
                                        size: 19.sp,
                                        color: const Color(0xFF4F5A53),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (viewModel.errorMessage != null) ...[
                                SizedBox(height: 6.h),
                                Text(
                                  viewModel.errorMessage!,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: const Color(0xFFD64545),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 12.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'We will send a 6-digit verification code to this number.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF7B837E),
                          ),
                        ),
                      ),
                      SizedBox(height: 22.h),
                      Consumer<OtpLoginViewModel>(
                        builder: (context, viewModel, _) {
                          return SizedBox(
                            width: double.infinity,
                            height: 52.h,
                            child: ElevatedButton(
                              onPressed: () => viewModel.sendOtp(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF395644),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26.r),
                                ),
                              ),
                              child: Text(
                                'Send OTP',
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
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 18.sp,
                            color: const Color(0xFF395644),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Use your registered mobile number',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(height: 28.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 108.w,
                              height: 118.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD9DBDF),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Your practice,\nanywhere.',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                      height: 1.25,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Consult your patients\nfrom one secure workspace.',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF7B837E),
                                      height: 1.35,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Contacting Zemyora support...',
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Need help? Contact support',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 36.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
