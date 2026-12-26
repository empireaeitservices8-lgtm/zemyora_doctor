import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/features/otp_login/model/send_otp_model.dart';
import 'package:zemyora_doctor/features/otp_login/repository/otp_login_repository.dart';
import 'package:zemyora_doctor/features/register/view/personal_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class OtpVerificationViewModel extends ViewModel {
  static const int otpLength = 4;
  static const int resendDurationSeconds = 30;

  final String countryCode;
  final String phoneNumber;
  final bool alreadyRegistered;
  final OtpLoginRepository _otpLoginRepository;

  late final List<TextEditingController> controllers;
  late final List<FocusNode> focusNodes;

  int _remainingSeconds = resendDurationSeconds;
  Timer? _resendTimer;
  String? _errorMessage;

  OtpVerificationViewModel({
    required this.countryCode,
    required this.phoneNumber,
    this.alreadyRegistered = false,
    OtpLoginRepository? otpLoginRepository,
  }) : _otpLoginRepository = otpLoginRepository ?? OtpLoginRepository() {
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
    if (digits.length >= 5) {
      final last5 = digits.substring(digits.length - 5);
      return '$countryCode ••••• $last5';
    }
    return '$countryCode ••••• 43210';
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

  Future<void> resendCode(BuildContext context) async {
    if (!canResend || isLoading) return;
    isLoading = true;
    notifyListeners();

    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    try {
      await _otpLoginRepository.sendOtp(
        request: SendOtpRequestModel(
          phoneNumber: '$countryCode$digits',
          country: 'IN',
        ),
        onSuccess: (response) {
          for (final c in controllers) {
            c.clear();
          }
          focusNodes.first.requestFocus();
          _startTimer();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  response.message.isNotEmpty
                      ? response.message
                      : 'Verification code resent',
                ),
              ),
            );
          }
        },
        onError: (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  error.message.isNotEmpty
                      ? error.message
                      : 'Failed to resend OTP',
                ),
              ),
            );
          }
        },
      );
    } catch (_) {
      // Handled in onError
    } finally {
      isLoading = false;
      notifyListeners();
    }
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

    if (alreadyRegistered) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        MainPageScreen.routeName,
        (route) => false,
      );
    } else {
      openCreateProfile(context);
    }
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
