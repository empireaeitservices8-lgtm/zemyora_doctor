import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step1_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/features/yoga/profile/repository/yoga_profile_repository.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_professional_details_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaPersonalDetailsViewModel extends ViewModel {
  static const List<String> genderOptions = [
    'Female',
    'Male',
    'Other',
    'Prefer not to say',
  ];

  static const List<String> countryOptions = [
    'India',
    'United Arab Emirates',
    'United States',
    'United Kingdom',
    'Singapore',
    'Australia',
  ];

  static const Map<String, List<String>> statesByCountry = {
    'India': [
      'Kerala',
      'Karnataka',
      'Tamil Nadu',
      'Maharashtra',
      'Delhi',
      'Gujarat',
      'Telangana',
      'West Bengal',
      'Rajasthan',
      'Uttar Pradesh',
    ],
    'United Arab Emirates': ['Dubai', 'Abu Dhabi', 'Sharjah'],
    'United States': ['California', 'New York', 'Texas', 'Florida'],
    'United Kingdom': ['England', 'Scotland', 'Wales'],
    'Singapore': ['Central', 'East', 'North', 'West'],
    'Australia': ['New South Wales', 'Victoria', 'Queensland'],
  };

  static const List<String> languageOptions = [
    'Malayalam',
    'English',
    'Hindi',
    'Tamil',
    'Kannada',
    'Telugu',
    'Sanskrit',
    'Marathi',
  ];

  final String countryCode;
  final String phoneNumber;
  final bool isEdit;
  final RegisterRepository _repository;
  final YogaProfileRepository _profileRepository;
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  File? _profileImage;
  String? _existingPhotoUrl;
  String _loadedPhoneNumber = '';
  String? _selectedGender;
  String? _selectedCountry;
  String? _selectedState;
  final List<String> _selectedLanguages = [];

  YogaPersonalDetailsViewModel({
    this.countryCode = '+91',
    this.phoneNumber = '',
    this.isEdit = false,
    RegisterRepository? repository,
    YogaProfileRepository? profileRepository,
  })  : _repository = repository ?? RegisterRepository(),
        _profileRepository = profileRepository ?? YogaProfileRepository();

  File? get profileImage => _profileImage;
  String? get existingPhotoUrl => _existingPhotoUrl;
  String? get selectedGender => _selectedGender;
  String? get selectedCountry => _selectedCountry;
  String? get selectedState => _selectedState;
  List<String> get selectedLanguages => List.unmodifiable(_selectedLanguages);

  List<String> get availableStates =>
      statesByCountry[_selectedCountry ?? 'India'] ??
      statesByCountry['India']!;

  String get formattedLanguages => _selectedLanguages.join(', ');

  String get formattedMobileNumber {
    final source =
        _loadedPhoneNumber.isNotEmpty ? _loadedPhoneNumber : phoneNumber;
    if (source.startsWith('+')) return source;
    final digits = source.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '$countryCode ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (digits.isNotEmpty) {
      return '$countryCode $digits';
    }
    return '';
  }

  Future<void> fetchPersonalDetails() async {
    isLoading = true;
    notifyListeners();
    try {
      await _profileRepository.getPersonalDetails(
        onSuccess: (response) {
          fullNameController.text = response.fullName;
          _loadedPhoneNumber = response.phoneNumber;
          if (response.gender.isNotEmpty) _selectedGender = response.gender;
          if (response.country.isNotEmpty) _selectedCountry = response.country;
          if (response.state.isNotEmpty) _selectedState = response.state;
          cityController.text = response.city;
          emailController.text = response.email;
          _selectedLanguages
            ..clear()
            ..addAll(response.languagesSpoken);
          _existingPhotoUrl = response.profilePhotoUrl;
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to load personal details.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to load personal details.', isError: true);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickProfilePhoto() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      _profileImage = File(picked.path);
      notifyListeners();
    }
  }

  void setGender(String value) {
    _selectedGender = value;
    notifyListeners();
  }

  void setCountry(String value) {
    _selectedCountry = value;
    final states = statesByCountry[value];
    if (states != null && !states.contains(_selectedState)) {
      _selectedState = null;
    }
    notifyListeners();
  }

  void setStateValue(String value) {
    _selectedState = value;
    notifyListeners();
  }

  void toggleLanguage(String language) {
    if (_selectedLanguages.contains(language)) {
      _selectedLanguages.remove(language);
    } else {
      _selectedLanguages.add(language);
    }
    notifyListeners();
  }

  bool validate() {
    if (fullNameController.text.trim().isEmpty) {
      showToast('Please enter your full name', isError: true);
      return false;
    }
    if (_selectedGender == null || _selectedGender!.isEmpty) {
      showToast('Please select your gender', isError: true);
      return false;
    }
    if (_selectedCountry == null || _selectedCountry!.isEmpty) {
      showToast('Please select your country', isError: true);
      return false;
    }
    if (_selectedState == null || _selectedState!.isEmpty) {
      showToast('Please select your state', isError: true);
      return false;
    }
    if (cityController.text.trim().isEmpty) {
      showToast('Please enter your city', isError: true);
      return false;
    }
    if (_selectedLanguages.isEmpty) {
      showToast('Please select at least one language', isError: true);
      return false;
    }
    return true;
  }

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) return;

    final sourcePhone =
        _loadedPhoneNumber.isNotEmpty ? _loadedPhoneNumber : phoneNumber;
    final digits = sourcePhone.replaceAll(RegExp(r'\D'), '');
    final fullPhone =
        sourcePhone.startsWith('+') ? sourcePhone : '$countryCode$digits';

    isLoading = true;
    notifyListeners();

    try {
      if (isEdit) {
        await _profileRepository.updatePersonalDetails(
          fullName: fullNameController.text.trim(),
          gender: _selectedGender ?? '',
          country: _selectedCountry ?? '',
          state: _selectedState ?? '',
          city: cityController.text.trim(),
          email: emailController.text.trim(),
          languagesSpoken: List<String>.from(_selectedLanguages),
          profilePhoto: _profileImage,
          onSuccess: (response) {
            if (!context.mounted) return;
            showToast(
              response.message ?? 'Personal details saved successfully.',
            );
            Navigator.pop(context, true);
          },
          onError: (error) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Failed to update personal details.',
              isError: true,
            );
          },
        );
        return;
      }

      await _repository.saveProfileStep1(
        request: ProfileStep1RequestModel(
          phoneNumber: fullPhone,
          role: 'YOGA',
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
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          if (isEdit) {
            Navigator.pop(context, true);
            return;
          }
          Navigator.pushNamed(
            context,
            YogaProfessionalDetailsScreen.routeName,
            arguments: YogaProfessionalDetailsParams(
              phoneNumber: response.phoneNumber.isNotEmpty
                  ? response.phoneNumber
                  : fullPhone,
            ),
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save profile details. Please try again.',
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
    cityController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
