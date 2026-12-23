import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora_doctor/features/create_profile_professional_details/view/create_profile_professional_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class CreateProfilePersonalDetailsViewModel extends ViewModel {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  final String countryCode;
  final String phoneNumber;

  File? _profileImage;
  String? _selectedLocation;
  final List<String> _selectedLanguages = [];
  String? _errorMessage;

  static const List<String> availableLocations = [
    'Kochi, Kerala',
    'Thiruvananthapuram, Kerala',
    'Kozhikode, Kerala',
    'Bengaluru, Karnataka',
    'Chennai, Tamil Nadu',
    'Hyderabad, Telangana',
    'Mumbai, Maharashtra',
    'Pune, Maharashtra',
    'New Delhi, Delhi',
    'Ahmedabad, Gujarat',
  ];

  static const List<String> availableLanguages = [
    'English',
    'Malayalam',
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
  String? get selectedLocation => _selectedLocation;
  List<String> get selectedLanguages => List.unmodifiable(_selectedLanguages);
  String? get errorMessage => _errorMessage;

  String get formattedLanguages => _selectedLanguages.join(', ');

  String get maskedPhone {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 3) {
      final last3 = digits.substring(digits.length - 3);
      return '$countryCode ••••• ••$last3';
    }
    return '$countryCode ••••• ••842';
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

  void setLocation(String location) {
    _selectedLocation = location;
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
    if (_selectedLocation == null || _selectedLocation!.isEmpty) {
      _errorMessage = 'Please select your city and state';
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
    emailController.dispose();
    super.dispose();
  }
}
