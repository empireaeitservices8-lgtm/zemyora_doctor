import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/register/view/medical_registration_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class CreateProfileProfessionalDetailsViewModel extends ViewModel {
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController clinicNameController = TextEditingController();
  final TextEditingController biographyController = TextEditingController();

  String? _selectedPrimaryQualification;
  String? _selectedAdditionalQualification;
  String? _selectedSpecialisation;
  String? _selectedPracticeType;
  String? _errorMessage;

  static const List<String> availablePrimaryQualifications = [
    'BAMS',
    'MD Ayurveda',
    'MS Ayurveda',
    'PhD Ayurveda',
    'Diploma in Ayurveda',
  ];

  static const List<String> availableAdditionalQualifications = [
    'MD Ayurveda',
    'MS Ayurveda',
    'PG Diploma in Panchakarma',
    'Fellowship in Yoga & Naturopathy',
    'None',
  ];

  static const List<String> availableSpecialisations = [
    'Ayurveda physician',
    'Panchakarma specialist',
    'Kayachikitsa (Internal Medicine)',
    'Stri Roga & Prasuti Tantra',
    'Shalya Tantra (Surgery)',
    'Shalakya Tantra (ENT & Ophthalmology)',
    'Kaumarabhritya (Pediatrics)',
    'Rasayana & Vajikarana',
  ];

  static const List<String> availablePracticeTypes = [
    'Clinic',
    'Hospital',
    'Independent',
    'Online only',
    'Clinic & Online',
  ];

  String? get selectedPrimaryQualification => _selectedPrimaryQualification;
  String? get selectedAdditionalQualification =>
      _selectedAdditionalQualification;
  String? get selectedSpecialisation => _selectedSpecialisation;
  String? get selectedPracticeType => _selectedPracticeType;
  String? get errorMessage => _errorMessage;

  void setPrimaryQualification(String value) {
    _selectedPrimaryQualification = value;
    _clearError();
    notifyListeners();
  }

  void setAdditionalQualification(String value) {
    _selectedAdditionalQualification = value;
    _clearError();
    notifyListeners();
  }

  void setSpecialisation(String value) {
    _selectedSpecialisation = value;
    _clearError();
    notifyListeners();
  }

  void setPracticeType(String value) {
    _selectedPracticeType = value;
    _clearError();
    notifyListeners();
  }

  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
  }

  bool validate() {
    if (_selectedPrimaryQualification == null ||
        _selectedPrimaryQualification!.isEmpty) {
      _errorMessage = 'Please select your primary qualification';
      notifyListeners();
      return false;
    }
    if (_selectedSpecialisation == null || _selectedSpecialisation!.isEmpty) {
      _errorMessage = 'Please select your specialisation';
      notifyListeners();
      return false;
    }
    if (experienceController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your years of experience';
      notifyListeners();
      return false;
    }
    if (_selectedPracticeType == null || _selectedPracticeType!.isEmpty) {
      _errorMessage = 'Please select your practice type';
      notifyListeners();
      return false;
    }
    if (clinicNameController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your clinic or hospital name';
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
      MedicalRegistrationScreen.routeName,
    );
  }

  @override
  void dispose() {
    experienceController.dispose();
    clinicNameController.dispose();
    biographyController.dispose();
    super.dispose();
  }
}
