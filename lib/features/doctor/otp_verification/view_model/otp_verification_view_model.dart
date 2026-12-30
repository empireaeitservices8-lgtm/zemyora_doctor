import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemyora_doctor/features/doctor/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/model/send_otp_model.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/repository/otp_login_repository.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view_model/otp_login_view_model.dart';
import 'package:zemyora_doctor/features/doctor/otp_verification/model/verify_otp_model.dart';
import 'package:zemyora_doctor/features/doctor/otp_verification/repository/otp_verification_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/view/personal_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/verification_pending_screen.dart';
import 'package:zemyora_doctor/features/wellness/main_page/view/wellness_main_page_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_personal_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/main_page/view/yoga_main_page_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_personal_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/utils/sp_keys.dart' as sp_keys;

class OtpVerificationViewModel extends ViewModel {
  static const int otpLength = 4;
  static const int resendDurationSeconds = 30;

  final String countryCode;
  final String countryIso;
  final String phoneNumber;
  final bool alreadyRegistered;
  final LoginRole role;
  final OtpLoginRepository _otpLoginRepository;
  final OtpVerificationRepository _otpVerificationRepository;

  late final List<TextEditingController> controllers;
  late final List<FocusNode> focusNodes;

  int _remainingSeconds = resendDurationSeconds;
  Timer? _resendTimer;
  String? _errorMessage;
  VerifyOtpResponseModel? _lastVerifyResponse;

  OtpVerificationViewModel({
    required this.countryCode,
    this.countryIso = 'IN',
    required this.phoneNumber,
    this.alreadyRegistered = false,
    this.role = LoginRole.doctor,
    OtpLoginRepository? otpLoginRepository,
    OtpVerificationRepository? otpVerificationRepository,
  })  : _otpLoginRepository = otpLoginRepository ?? OtpLoginRepository(),
        _otpVerificationRepository =
            otpVerificationRepository ?? OtpVerificationRepository() {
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
  VerifyOtpResponseModel? get lastVerifyResponse => _lastVerifyResponse;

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

  String get _roleApiValue => switch (role) {
        LoginRole.doctor => 'DOCTOR',
        LoginRole.yogaInstructor => 'YOGA',
        LoginRole.wellnessCoach => 'WELLNESS',
      };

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
          country: countryIso,
          role: _roleApiValue,
        ),
        onSuccess: (response) {
          for (final c in controllers) {
            c.clear();
          }
          focusNodes.first.requestFocus();
          _startTimer();
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Verification code resent',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty ? error.message : 'Failed to resend OTP',
            isError: true,
          );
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
    if (role == LoginRole.wellnessCoach) {
      Navigator.pushNamed(
        context,
        WellnessPersonalDetailsScreen.routeName,
        arguments: WellnessPersonalDetailsParams(
          countryCode: countryCode,
          phoneNumber: phoneNumber,
        ),
      );
      return;
    }
    if (role == LoginRole.yogaInstructor) {
      Navigator.pushNamed(
        context,
        YogaPersonalDetailsScreen.routeName,
        arguments: YogaPersonalDetailsParams(
          countryCode: countryCode,
          phoneNumber: phoneNumber,
        ),
      );
      return;
    }
    Navigator.pushNamed(
      context,
      CreateProfilePersonalDetailsScreen.routeName,
      arguments: CreateProfilePersonalDetailsParams(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
      ),
    );
  }

  Future<void> verifyAndSignIn(BuildContext context) async {
    if (isLoading) return;
    if (otpCode.length < otpLength) {
      _errorMessage = 'Please enter the complete $otpLength-digit code';
      notifyListeners();
      return;
    }

    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final fullPhoneNumber = '$countryCode$digits';

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _otpVerificationRepository.verifyOtp(
        request: VerifyOtpRequestModel(
          phoneNumber: fullPhoneNumber,
          code: otpCode,
          country: countryIso,
          role: _roleApiValue,
        ),
        onSuccess: (response) async {
          _lastVerifyResponse = response;
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }

          final isYoga =
              role == LoginRole.yogaInstructor || response.isYogaRole;
          final isWellness =
              role == LoginRole.wellnessCoach || response.isWellnessRole;

          if (!response.alreadyRegistered) {
            if (isWellness) {
              Navigator.pushNamed(
                context,
                WellnessPersonalDetailsScreen.routeName,
                arguments: WellnessPersonalDetailsParams(
                  countryCode: countryCode,
                  phoneNumber: phoneNumber,
                ),
              );
            } else if (isYoga) {
              Navigator.pushNamed(
                context,
                YogaPersonalDetailsScreen.routeName,
                arguments: YogaPersonalDetailsParams(
                  countryCode: countryCode,
                  phoneNumber: phoneNumber,
                ),
              );
            } else {
              Navigator.pushNamed(
                context,
                CreateProfilePersonalDetailsScreen.routeName,
                arguments: CreateProfilePersonalDetailsParams(
                  countryCode: countryCode,
                  phoneNumber: phoneNumber,
                ),
              );
            }
            return;
          }

          if (!response.isApproved ||
              response.verificationStatus?.toUpperCase() == 'PENDING') {
            Navigator.pushNamedAndRemoveUntil(
              context,
              VerificationPendingScreen.routeName,
              (route) => false,
              arguments: VerificationPendingParams(
                message: response.message,
                verificationStatus: response.verificationStatus ?? 'PENDING',
                isYogaFlow: isYoga,
                isWellnessFlow: isWellness,
              ),
            );
            return;
          }

          final authToken = response.effectiveToken;
          final sp = await SharedPreferences.getInstance();
          if (authToken != null && authToken.isNotEmpty) {
            await sp.setString(sp_keys.keyToken, authToken);
            await WebAPIService().initTokenToHeader();
          }
          await sp.setString(
            sp_keys.keyRole,
            response.role ??
                (isWellness
                    ? 'WELLNESS_COACH'
                    : isYoga
                        ? 'YOGA_INSTRUCTOR'
                        : 'DOCTOR'),
          );
          if (!context.mounted) return;

          Navigator.pushNamedAndRemoveUntil(
            context,
            isWellness
                ? WellnessMainPageScreen.routeName
                : isYoga
                    ? YogaMainPageScreen.routeName
                    : MainPageScreen.routeName,
            (route) => false,
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Invalid or expired OTP. Please try again.';
          notifyListeners();
          if (_errorMessage != null) {
            showToast(_errorMessage!, isError: true);
          }
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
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
