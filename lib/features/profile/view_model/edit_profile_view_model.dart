import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class EditProfileViewModel extends ViewModel {
  final TextEditingController fullNameController =
      TextEditingController(text: 'Dr. Meera Nair');
  final TextEditingController mobileController =
      TextEditingController(text: '+91 98765 43210');
  final TextEditingController emailController =
      TextEditingController(text: 'meera@example.com');
  final TextEditingController countryController =
      TextEditingController(text: 'India');
  final TextEditingController stateController =
      TextEditingController(text: 'Kerala');
  final TextEditingController cityController =
      TextEditingController(text: 'Kochi');

  final ImagePicker _imagePicker = ImagePicker();

  File? _profileImage;
  final List<String> _selectedLanguages = ['Malayalam', 'English'];

  static const List<String> availableLanguages = [
    'Malayalam',
    'English',
    'Hindi',
    'Tamil',
    'Kannada',
    'Telugu',
    'Sanskrit',
  ];

  File? get profileImage => _profileImage;
  List<String> get selectedLanguages => List.unmodifiable(_selectedLanguages);
  String get formattedLanguages => _selectedLanguages.join(', ');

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

  void toggleLanguage(String lang) {
    if (_selectedLanguages.contains(lang)) {
      _selectedLanguages.remove(lang);
    } else {
      _selectedLanguages.add(lang);
    }
    notifyListeners();
  }

  void saveChanges(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile changes saved')),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    fullNameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    countryController.dispose();
    stateController.dispose();
    cityController.dispose();
    super.dispose();
  }
}
