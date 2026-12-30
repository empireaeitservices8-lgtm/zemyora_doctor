import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step2_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/view/medical_registration_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class CreateProfileProfessionalDetailsViewModel extends ViewModel {
  final String phoneNumber;
  final RegisterRepository _repository;
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController clinicNameController = TextEditingController();
  final TextEditingController biographyController = TextEditingController();

  String? _selectedPrimaryQualification;
  String? _selectedAdditionalQualification;
  String? _selectedSpecialisation;
  String? _selectedPracticeType;
  String? _errorMessage;
  String? _optionsError;
  bool _isLoadingOptions = false;
  ProfileStep2ResponseModel? _lastResponse;

  List<String> _primaryQualifications = [];
  List<String> _additionalQualifications = [];
  List<String> _specialisations = [];
  List<String> _practiceTypes = [];

  CreateProfileProfessionalDetailsViewModel({
    this.phoneNumber = '',
    RegisterRepository? repository,
  }) : _repository = repository ?? RegisterRepository() {
    fetchOptions();
  }

  List<String> get primaryQualifications => _primaryQualifications;
  List<String> get additionalQualifications => _additionalQualifications;
  List<String> get specialisations => _specialisations;
  List<String> get practiceTypes => _practiceTypes;
  bool get isLoadingOptions => _isLoadingOptions;
  String? get optionsError => _optionsError;
  ProfileStep2ResponseModel? get lastResponse => _lastResponse;

  String? get selectedPrimaryQualification => _selectedPrimaryQualification;
  String? get selectedAdditionalQualification =>
      _selectedAdditionalQualification;
  String? get selectedSpecialisation => _selectedSpecialisation;
  String? get selectedPracticeType => _selectedPracticeType;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getProfileStep2Options(
        onSuccess: (options) {
          _primaryQualifications = options.primaryQualifications;
          _additionalQualifications = options.additionalQualifications;
          _specialisations = options.specialisations;
          _practiceTypes = options.practiceTypes;
        },
        onError: (error) {
          _optionsError = error.message.isNotEmpty
              ? error.message
              : 'Failed to load options. Please try again.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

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

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) {
      if (_errorMessage != null) {
        showToast(_errorMessage!, isError: true);
      }
      return;
    }

    final years = int.tryParse(experienceController.text.trim()) ?? 0;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.saveProfileStep2(
        request: ProfileStep2RequestModel(
          phoneNumber: phoneNumber,
          primaryQualification: _selectedPrimaryQualification ?? '',
          additionalQualifications: _selectedAdditionalQualification ?? '',
          specialisation: _selectedSpecialisation ?? '',
          yearsOfExperience: years,
          practiceType: _selectedPracticeType ?? '',
          clinicName: clinicNameController.text.trim(),
          biography: biographyController.text.trim(),
        ),
        onSuccess: (response) {
          _lastResponse = response;
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamed(
            context,
            MedicalRegistrationScreen.routeName,
            arguments: MedicalRegistrationParams(
              phoneNumber: phoneNumber,
            ),
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to save professional details. Please try again.';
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
    experienceController.dispose();
    clinicNameController.dispose();
    biographyController.dispose();
    super.dispose();
  }
}
