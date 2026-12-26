import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class ProfileViewModel extends ViewModel {
  String get doctorName => 'Dr. Meera Nair';
  String get specialization => 'Ayurveda physician';
  String get credentialsSummary => 'BAMS • 12 years';

  void signOut(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      OtpLoginScreen.routeName,
      (route) => false,
    );
  }
}
