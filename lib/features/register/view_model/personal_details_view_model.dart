import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora_doctor/features/register/view/professional_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class CreateProfilePersonalDetailsViewModel extends ViewModel {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  final String countryCode;
  final String phoneNumber;

  File? _profileImage;
  String? _selectedGender;
  String? _selectedCountry = 'India';
  String? _selectedState;
  final List<String> _selectedLanguages = [];
  String? _errorMessage;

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
  });

  File? get profileImage => _profileImage;
  String? get selectedGender => _selectedGender;
  String? get selectedCountry => _selectedCountry;
  String? get selectedState => _selectedState;
  List<String> get selectedLanguages => List.unmodifiable(_selectedLanguages);
  String? get errorMessage => _errorMessage;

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

  void onContinue(BuildContext context) {
    if (!validate()) return;
    Navigator.pushNamed(
      context,
      CreateProfileProfessionalDetailsScreen.routeName,
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    cityController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
