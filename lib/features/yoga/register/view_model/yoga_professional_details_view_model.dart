import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step2_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step2_options_model.dart';
import 'package:zemyora_doctor/features/yoga/register/repository/yoga_register_repository.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_teaching_credentials_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaProfessionalDetailsViewModel extends ViewModel {
  final String phoneNumber;
  final YogaRegisterRepository _repository;

  final TextEditingController experienceController = TextEditingController();
  final TextEditingController studioNameController = TextEditingController();
  final TextEditingController biographyController = TextEditingController();

  YogaProfileStep2OptionsModel _options = const YogaProfileStep2OptionsModel();
  bool _isLoadingOptions = false;
  String? _optionsError;

  String? _selectedPrimaryQualification;
  String? _selectedAdditionalQualification;
  final List<String> _selectedSpecialisations = [];
  String? _selectedTeachingType;

  YogaProfessionalDetailsViewModel({
    this.phoneNumber = '',
    YogaRegisterRepository? repository,
  }) : _repository = repository ?? YogaRegisterRepository() {
    fetchOptions();
  }

  List<String> get primaryQualificationOptions =>
      _options.primaryQualifications;
  List<String> get additionalQualificationOptions =>
      _options.additionalQualifications;
  List<String> get specialisationOptions => _options.specialisations;
  List<String> get teachingTypeOptions => _options.teachingTypes;
  bool get isLoadingOptions => _isLoadingOptions;
  String? get optionsError => _optionsError;

  String? get selectedPrimaryQualification => _selectedPrimaryQualification;
  String? get selectedAdditionalQualification =>
      _selectedAdditionalQualification;
  List<String> get selectedSpecialisations =>
      List.unmodifiable(_selectedSpecialisations);
  String get formattedSpecialisations => _selectedSpecialisations.join(', ');
  String? get selectedTeachingType => _selectedTeachingType;

  Future<void> fetchOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getProfileStep2Options(
        onSuccess: (response) {
          _options = response;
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
    notifyListeners();
  }

  void setAdditionalQualification(String value) {
    _selectedAdditionalQualification = value;
    notifyListeners();
  }

  void toggleSpecialisation(String value) {
    if (_selectedSpecialisations.contains(value)) {
      _selectedSpecialisations.remove(value);
    } else {
      _selectedSpecialisations.add(value);
    }
    notifyListeners();
  }

  void setTeachingType(String value) {
    _selectedTeachingType = value;
    notifyListeners();
  }

  bool validate() {
    if (_selectedPrimaryQualification == null ||
        _selectedPrimaryQualification!.isEmpty) {
      showToast('Please select your primary qualification', isError: true);
      return false;
    }
    if (_selectedSpecialisations.isEmpty) {
      showToast('Please select at least one specialisation', isError: true);
      return false;
    }
    if (experienceController.text.trim().isEmpty) {
      showToast('Please enter your years of experience', isError: true);
      return false;
    }
    if (_selectedTeachingType == null || _selectedTeachingType!.isEmpty) {
      showToast('Please select your teaching type', isError: true);
      return false;
    }
    return true;
  }

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) return;

    final years = int.tryParse(experienceController.text.trim()) ?? 0;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveProfileStep2(
        request: YogaProfileStep2RequestModel(
          phoneNumber: phoneNumber,
          country: 'IN',
          primaryQualification: _selectedPrimaryQualification ?? '',
          additionalQualifications: _selectedAdditionalQualification ?? '',
          specialisations: List<String>.from(_selectedSpecialisations),
          yearsOfExperience: years,
          teachingType: _selectedTeachingType ?? '',
          studioName: studioNameController.text.trim(),
          biography: biographyController.text.trim(),
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamed(
            context,
            YogaTeachingCredentialsScreen.routeName,
            arguments: YogaTeachingCredentialsParams(
              phoneNumber: phoneNumber,
            ),
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save professional details. Please try again.',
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
    experienceController.dispose();
    studioNameController.dispose();
    biographyController.dispose();
    super.dispose();
  }
}
