import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/create_profile_personal_details/view/create_profile_personal_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class OtpVerificationViewModel extends ViewModel {
  static const int otpLength = 4;
  static const int resendDurationSeconds = 30;

  final String countryCode;
  final String phoneNumber;

  late final List<TextEditingController> controllers;
  late final List<FocusNode> focusNodes;

  int _remainingSeconds = resendDurationSeconds;
  Timer? _resendTimer;
  String? _errorMessage;

  OtpVerificationViewModel({
    required this.countryCode,
    required this.phoneNumber,
  }) {
    controllers = List.generate(otpLength, (_) => TextEditingController());
    focusNodes = List.generate(otpLength, (_) => FocusNode());
    for (final node in focusNodes) {
      node.addListener(notifyListeners);
    }
    _startTimer();
  }

  int get remainingSeconds => _remainingSeconds;
  bool get canResend => _remainingSeconds == 0;
  String? get errorMessage => _errorMessage;

  String get formattedCountdown {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get maskedPhone {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 3) {
      final last3 = digits.substring(digits.length - 3);
      return '$countryCode ••••• ••$last3';
    }
    return '$countryCode ••••• ••842';
  }

  String get otpCode => controllers.map((c) => c.text).join();

  void _startTimer() {
    _resendTimer?.cancel();
    _remainingSeconds = resendDurationSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  void onDigitChanged(int index, String value) {
    if (_errorMessage != null) {
      _errorMessage = null;
    }

    if (value.length > 1) {
      // Handle paste across boxes
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < otpLength; i++) {
        controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex =
          digits.length >= otpLength ? otpLength - 1 : digits.length;
      focusNodes[nextIndex].requestFocus();
      notifyListeners();
      return;
    }

    if (value.isNotEmpty && index < otpLength - 1) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
    notifyListeners();
  }

  void resendCode(BuildContext context) {
    if (!canResend) return;
    for (final c in controllers) {
      c.clear();
    }
    focusNodes.first.requestFocus();
    _startTimer();
    notifyListeners();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verification code resent')),
    );
  }

  void openCreateProfile(BuildContext context) {
    Navigator.pushNamed(
      context,
      CreateProfilePersonalDetailsScreen.routeName,
      arguments: CreateProfilePersonalDetailsParams(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
      ),
    );
  }

  void verifyAndSignIn(BuildContext context) {
    if (otpCode.length < otpLength) {
      _errorMessage = 'Please enter the complete $otpLength-digit code';
      notifyListeners();
      return;
    }
    _errorMessage = null;
    notifyListeners();

    // New user flow: proceed to Create Profile
    openCreateProfile(context);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }
}
