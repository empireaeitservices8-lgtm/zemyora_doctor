import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/create_profile_upload_documents/view/create_profile_upload_documents_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class CreateProfileProfessionalDetailsViewModel extends ViewModel {
  final TextEditingController registrationNumberController =
      TextEditingController();
  final TextEditingController councilController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController consultationFeeController =
      TextEditingController();

  String? _selectedQualification;
  String? _selectedSpecialization;
  String? _errorMessage;

  static const List<String> availableQualifications = [
    'BAMS',
    'MD (Ayurveda)',
    'MS (Ayurveda)',
    'PhD (Ayurveda)',
    'Diploma in Ayurveda',
  ];

  static const List<String> availableSpecializations = [
    'General Ayurveda',
    'Panchakarma',
    'Kayachikitsa (Internal Medicine)',
    'Stri Roga & Prasuti Tantra',
    'Shalya Tantra (Surgery)',
    'Shalakya Tantra (ENT & Ophthalmology)',
    'Kaumarabhritya (Pediatrics)',
    'Rasayana & Vajikarana',
  ];

  String? get selectedQualification => _selectedQualification;
  String? get selectedSpecialization => _selectedSpecialization;
  String? get errorMessage => _errorMessage;

  void setQualification(String value) {
    _selectedQualification = value;
    _clearError();
    notifyListeners();
  }

  void setSpecialization(String value) {
    _selectedSpecialization = value;
    _clearError();
    notifyListeners();
  }

  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
  }

  bool validate() {
    if (_selectedQualification == null || _selectedQualification!.isEmpty) {
      _errorMessage = 'Please select your qualification';
      notifyListeners();
      return false;
    }
    if (_selectedSpecialization == null || _selectedSpecialization!.isEmpty) {
      _errorMessage = 'Please select your specialization';
      notifyListeners();
      return false;
    }
    if (registrationNumberController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your registration number';
      notifyListeners();
      return false;
    }
    if (councilController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your registering council or authority';
      notifyListeners();
      return false;
    }
    if (experienceController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your years of experience';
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
      CreateProfileUploadDocumentsScreen.routeName,
    );
  }

  @override
  void dispose() {
    registrationNumberController.dispose();
    councilController.dispose();
    experienceController.dispose();
    consultationFeeController.dispose();
    super.dispose();
  }
}
