import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step1_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/view/professional_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class CreateProfilePersonalDetailsViewModel extends ViewModel {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  final String countryCode;
  final String phoneNumber;
  final RegisterRepository _repository;

  File? _profileImage;
  String? _selectedGender;
  String? _selectedCountry = 'India';
  String? _selectedState;
  final List<String> _selectedLanguages = [];
  String? _errorMessage;
  ProfileStep1ResponseModel? _lastResponse;

  static const List<String> availableGenders = [
    'Female',
    'Male',
    'Other',
  ];

  static const List<String> availableCountries = [
    'India',
    'United Arab Emirates',
    'United States',
    'United Kingdom',
    'Singapore',
    'Australia',
  ];

  static const List<String> availableStates = [
    'Kerala',
    'Karnataka',
    'Tamil Nadu',
    'Maharashtra',
    'Telangana',
    'Andhra Pradesh',
    'Delhi',
    'Gujarat',
    'Rajasthan',
    'West Bengal',
  ];

  static const List<String> availableLanguages = [
    'Malayalam',
    'English',
    'Hindi',
    'Tamil',
    'Kannada',
    'Telugu',
    'Marathi',
    'Sanskrit',
  ];

  CreateProfilePersonalDetailsViewModel({
    required this.countryCode,
    required this.phoneNumber,
    RegisterRepository? repository,
  }) : _repository = repository ?? RegisterRepository();

  File? get profileImage => _profileImage;
  String? get selectedGender => _selectedGender;
  String? get selectedCountry => _selectedCountry;
  String? get selectedState => _selectedState;
  List<String> get selectedLanguages => List.unmodifiable(_selectedLanguages);
  String? get errorMessage => _errorMessage;
  ProfileStep1ResponseModel? get lastResponse => _lastResponse;

  String get formattedLanguages => _selectedLanguages.join(', ');

  String get formattedPhone {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '$countryCode ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (digits.isNotEmpty) {
      return '$countryCode $digits';
    }
    return '$countryCode 98765 43210';
  }

  Future<void> pickProfilePhoto() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      _profileImage = File(picked.path);
      notifyListeners();
    }
  }

  void setGender(String gender) {
    _selectedGender = gender;
    _clearError();
    notifyListeners();
  }

  void setCountry(String country) {
    _selectedCountry = country;
    _clearError();
    notifyListeners();
  }

  void setStateName(String state) {
    _selectedState = state;
    _clearError();
    notifyListeners();
  }

  void toggleLanguage(String language) {
    if (_selectedLanguages.contains(language)) {
      _selectedLanguages.remove(language);
    } else {
      _selectedLanguages.add(language);
    }
    _clearError();
    notifyListeners();
  }

  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
  }

  bool validate() {
    if (fullNameController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your full name';
      notifyListeners();
      return false;
    }
    if (_selectedGender == null || _selectedGender!.isEmpty) {
      _errorMessage = 'Please select your gender';
      notifyListeners();
      return false;
    }
    if (_selectedCountry == null || _selectedCountry!.isEmpty) {
      _errorMessage = 'Please select your country';
      notifyListeners();
      return false;
    }
    if (_selectedState == null || _selectedState!.isEmpty) {
      _errorMessage = 'Please select your state';
      notifyListeners();
      return false;
    }
    if (cityController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your city';
      notifyListeners();
      return false;
    }
    if (_selectedLanguages.isEmpty) {
      _errorMessage = 'Please select at least one language';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) {
      if (_errorMessage != null) {
        showToast(_errorMessage!, isError: true);
      }
      return;
    }

    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final fullPhoneNumber =
        phoneNumber.startsWith('+') ? phoneNumber : '$countryCode$digits';

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.saveProfileStep1(
        request: ProfileStep1RequestModel(
          phoneNumber: fullPhoneNumber,
          role: 'DOCTOR',
          fullName: fullNameController.text.trim(),
          email: emailController.text.trim(),
          location: cityController.text.trim(),
          gender: _selectedGender ?? '',
          country: _selectedCountry ?? '',
          state: _selectedState ?? '',
          city: cityController.text.trim(),
          languagesSpoken: List<String>.from(_selectedLanguages),
          profilePhoto: _profileImage,
        ),
        onSuccess: (response) {
          _lastResponse = response;
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamed(
            context,
            CreateProfileProfessionalDetailsScreen.routeName,
            arguments: CreateProfileProfessionalDetailsParams(
              phoneNumber: response.phoneNumber.isNotEmpty
                  ? response.phoneNumber
                  : fullPhoneNumber,
            ),
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to save profile details. Please try again.';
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
    fullNameController.dispose();
    cityController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
