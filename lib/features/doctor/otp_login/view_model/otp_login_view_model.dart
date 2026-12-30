import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/model/send_otp_model.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/repository/otp_login_repository.dart';
import 'package:zemyora_doctor/features/doctor/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum LoginRole { doctor, yogaInstructor, wellnessCoach }

class CountryCodeOption {
  final String name;
  final String iso;
  final String dialCode;
  final String flag;

  const CountryCodeOption({
    required this.name,
    required this.iso,
    required this.dialCode,
    required this.flag,
  });
}

class OtpLoginViewModel extends ViewModel {
  static const List<CountryCodeOption> supportedCountries = [
    CountryCodeOption(name: 'India', iso: 'IN', dialCode: '+91', flag: '🇮🇳'),
    CountryCodeOption(
        name: 'United Arab Emirates', iso: 'AE', dialCode: '+971', flag: '🇦🇪'),
    CountryCodeOption(
        name: 'United States', iso: 'US', dialCode: '+1', flag: '🇺🇸'),
    CountryCodeOption(
        name: 'United Kingdom', iso: 'GB', dialCode: '+44', flag: '🇬🇧'),
    CountryCodeOption(
        name: 'Singapore', iso: 'SG', dialCode: '+65', flag: '🇸🇬'),
    CountryCodeOption(
        name: 'Australia', iso: 'AU', dialCode: '+61', flag: '🇦🇺'),
  ];

  final OtpLoginRepository _repository;
  final TextEditingController phoneController = TextEditingController();

  CountryCodeOption _selectedCountry = supportedCountries.first;
  LoginRole _selectedRole = LoginRole.doctor;
  String? _errorMessage;
  SendOtpResponseModel? _lastResponse;

  OtpLoginViewModel({OtpLoginRepository? repository})
      : _repository = repository ?? OtpLoginRepository();

  CountryCodeOption get selectedCountry => _selectedCountry;
  LoginRole get selectedRole => _selectedRole;
  bool get isYogaInstructor => _selectedRole == LoginRole.yogaInstructor;
  bool get isWellnessCoach => _selectedRole == LoginRole.wellnessCoach;
  String get roleApiValue => switch (_selectedRole) {
        LoginRole.doctor => 'DOCTOR',
        LoginRole.yogaInstructor => 'YOGA',
        LoginRole.wellnessCoach => 'WELLNESS',
      };
  String get welcomeTitle => switch (_selectedRole) {
        LoginRole.doctor => 'Welcome, doctor',
        LoginRole.yogaInstructor => 'Welcome, instructor',
        LoginRole.wellnessCoach => 'Welcome, wellness coach',
      };
  String get countryCode => _selectedCountry.dialCode;
  String get countryIso => _selectedCountry.iso;
  String? get errorMessage => _errorMessage;
  SendOtpResponseModel? get lastResponse => _lastResponse;

  void selectRole(LoginRole role) {
    if (_selectedRole == role) return;
    _selectedRole = role;
    notifyListeners();
  }

  void selectCountry(CountryCodeOption country) {
    _selectedCountry = country;
    notifyListeners();
  }

  void onPhoneChanged(String value) {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  bool validatePhone() {
    final digits = phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      _errorMessage = 'Please enter a valid 10-digit mobile number';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<void> sendOtp(BuildContext context) async {
    if (isLoading) return;
    if (!validatePhone()) {
      if (_errorMessage != null) {
        showToast(_errorMessage!, isError: true);
      }
      return;
    }

    final rawPhone = phoneController.text.replaceAll(RegExp(r'\D'), '');
    final fullPhoneNumber = '$countryCode$rawPhone';

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.sendOtp(
        request: SendOtpRequestModel(
          phoneNumber: fullPhoneNumber,
          country: countryIso,
          role: roleApiValue,
        ),
        onSuccess: (response) {
          _lastResponse = response;
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamed(
            context,
            OtpVerificationScreen.routeName,
            arguments: OtpVerificationParams(
              countryCode: countryCode,
              countryIso: countryIso,
              phoneNumber: rawPhone,
              alreadyRegistered: response.alreadyRegistered,
              otpHint: response.otp,
              role: _selectedRole,
            ),
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to send OTP. Please try again.';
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
    phoneController.dispose();
    super.dispose();
  }
}
