import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class SplashViewModel extends ViewModel {
  void onGetStarted(BuildContext context) {
    Navigator.pushNamed(context, OtpLoginScreen.routeName);
  }
}
