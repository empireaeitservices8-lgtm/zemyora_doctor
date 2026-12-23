import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class OtpLoginViewModel extends ViewModel {
  final TextEditingController phoneController = TextEditingController();
  final String countryCode = '+91';

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void onPhoneChanged(String value) {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  bool validatePhone() {
    final digits = phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      _errorMessage = 'Please enter a valid 10-digit mobile number';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void sendOtp(BuildContext context) {
    if (!validatePhone()) return;

    final phone = phoneController.text.trim();
    Navigator.pushNamed(
      context,
      OtpVerificationScreen.routeName,
      arguments: OtpVerificationParams(
        countryCode: countryCode,
        phoneNumber: phone,
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }
}
