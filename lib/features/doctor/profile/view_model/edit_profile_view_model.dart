import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/edit_profile_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/repository/profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class EditProfileViewModel extends ViewModel {
  final ProfileRepository _repository;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController countryController =
      TextEditingController(text: 'India');
  final TextEditingController stateController =
      TextEditingController(text: 'Kerala');
  final TextEditingController cityController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  File? _profileImage;
  String? _networkPhotoUrl;
  final List<String> _selectedLanguages = [];
  bool _isLoadingProfile = false;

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

  EditProfileViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository() {
    fetchProfile();
  }

  File? get profileImage => _profileImage;
  String? get networkPhotoUrl => _networkPhotoUrl;
  bool get isLoadingProfile => _isLoadingProfile;
  List<String> get selectedLanguages => List.unmodifiable(_selectedLanguages);
  String get formattedLanguages => _selectedLanguages.join(', ');

  Future<void> fetchProfile() async {
    if (_isLoadingProfile) return;
    _isLoadingProfile = true;
    notifyListeners();

    try {
      await _repository.getDoctorProfile(
        onSuccess: (data) {
          fullNameController.text = data.fullName;
          mobileController.text = data.phoneNumber;
          emailController.text = data.email;
          if (data.location.isNotEmpty) {
            cityController.text = data.location;
          }
          _selectedLanguages
            ..clear()
            ..addAll(data.languagesSpoken);
          final photo = data.profilePhotoUrl?.trim();
          _networkPhotoUrl = (photo != null && photo.isNotEmpty) ? photo : null;
        },
        onError: (_) {
          // Keep editable state if fetch fails
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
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

  void toggleLanguage(String lang) {
    if (_selectedLanguages.contains(lang)) {
      _selectedLanguages.remove(lang);
    } else {
      _selectedLanguages.add(lang);
    }
    notifyListeners();
  }

  String _mapCountryToIso(String raw) {
    final v = raw.trim();
    switch (v.toLowerCase()) {
      case 'india':
      case 'in':
        return 'IN';
      case 'united arab emirates':
      case 'uae':
      case 'ae':
        return 'AE';
      case 'united states':
      case 'usa':
      case 'us':
        return 'US';
      case 'united kingdom':
      case 'uk':
      case 'gb':
        return 'GB';
      case 'singapore':
      case 'sg':
        return 'SG';
      case 'australia':
      case 'au':
        return 'AU';
      default:
        return v.length == 2 ? v.toUpperCase() : 'IN';
    }
  }

  Future<void> saveChanges(BuildContext context) async {
    if (isLoading) return;

    if (fullNameController.text.trim().isEmpty) {
      showToast('Please enter your full name', isError: true);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _repository.editDoctorProfile(
        request: EditProfileRequestModel(
          fullName: fullNameController.text.trim(),
          email: emailController.text.trim(),
          country: _mapCountryToIso(countryController.text),
          state: stateController.text.trim(),
          city: cityController.text.trim(),
          languagesSpoken: List<String>.from(_selectedLanguages),
          profilePhoto: _profileImage,
        ),
        onSuccess: (response) {
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Profile updated successfully.',
          );
          if (context.mounted) {
            Navigator.pop(context);
          }
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to update profile.',
            isError: true,
          );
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
    mobileController.dispose();
    emailController.dispose();
    countryController.dispose();
    stateController.dispose();
    cityController.dispose();
    super.dispose();
  }
}
