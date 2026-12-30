import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_profile_step2_model.dart';
import 'package:zemyora_doctor/features/wellness/register/repository/wellness_register_repository.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_coaching_credentials_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessCoachingDetailsViewModel extends ViewModel {
  final String phoneNumber;
  final bool isEdit;
  final WellnessRegisterRepository _repository;

  final TextEditingController experienceController = TextEditingController();
  final TextEditingController organisationController = TextEditingController();
  final TextEditingController biographyController = TextEditingController();

  List<String> _focusAreaOptions = [];
  List<String> _coachingQualificationOptions = [];
  List<String> _practiceTypeOptions = [];
  List<String> _sessionFormatOptions = [];
  bool _isOptionsLoading = false;

  final List<String> _selectedFocusAreas = [];
  String? _selectedQualification;
  String? _selectedPracticeType;
  String? _selectedSessionFormat;

  WellnessCoachingDetailsViewModel({
    this.phoneNumber = '',
    this.isEdit = false,
    WellnessRegisterRepository? repository,
  }) : _repository = repository ?? WellnessRegisterRepository();

  List<String> get focusAreaOptions => List.unmodifiable(_focusAreaOptions);
  List<String> get coachingQualificationOptions =>
      List.unmodifiable(_coachingQualificationOptions);
  List<String> get practiceTypeOptions =>
      List.unmodifiable(_practiceTypeOptions);
  List<String> get sessionFormatOptions =>
      List.unmodifiable(_sessionFormatOptions);
  bool get isOptionsLoading => _isOptionsLoading;

  List<String> get selectedFocusAreas => List.unmodifiable(_selectedFocusAreas);
  String get formattedFocusAreas => _selectedFocusAreas.join(', ');
  String? get selectedQualification => _selectedQualification;
  String? get selectedPracticeType => _selectedPracticeType;
  String? get selectedSessionFormat => _selectedSessionFormat;

  Future<void> fetchStep2Options() async {
    if (_isOptionsLoading) return;
    _isOptionsLoading = true;
    notifyListeners();

    try {
      await _repository.getProfileStep2Options(
        onSuccess: (response) {
          _focusAreaOptions = response.focusAreas;
          _coachingQualificationOptions = response.coachingQualifications;
          _practiceTypeOptions = response.practiceTypes;
          _sessionFormatOptions = response.sessionFormats;
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Unable to load coaching options.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isOptionsLoading = false;
      notifyListeners();
    }
  }

  void toggleFocusArea(String area) {
    if (_selectedFocusAreas.contains(area)) {
      _selectedFocusAreas.remove(area);
    } else {
      _selectedFocusAreas.add(area);
    }
    notifyListeners();
  }

  void setQualification(String value) {
    _selectedQualification = value;
    notifyListeners();
  }

  void setPracticeType(String value) {
    _selectedPracticeType = value;
    notifyListeners();
  }

  void setSessionFormat(String value) {
    _selectedSessionFormat = value;
    notifyListeners();
  }

  bool validate() {
    if (_selectedFocusAreas.isEmpty) {
      showToast('Please select at least one wellness focus area', isError: true);
      return false;
    }
    if (_selectedQualification == null || _selectedQualification!.isEmpty) {
      showToast('Please select your coaching qualification', isError: true);
      return false;
    }
    if (experienceController.text.trim().isEmpty) {
      showToast('Please enter your experience', isError: true);
      return false;
    }
    if (_selectedPracticeType == null || _selectedPracticeType!.isEmpty) {
      showToast('Please select your practice type', isError: true);
      return false;
    }
    if (_selectedSessionFormat == null || _selectedSessionFormat!.isEmpty) {
      showToast('Please select session formats', isError: true);
      return false;
    }
    return true;
  }

  List<String> _buildSessionFormatsList() {
    final value = (_selectedSessionFormat ?? '').trim();
    if (value.isEmpty) return const [];
    if (value.toLowerCase() == 'individual and group') {
      return const ['Individual', 'Group'];
    }
    return [value];
  }

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) return;

    final years = int.tryParse(experienceController.text.trim()) ?? 0;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveProfileStep2(
        request: WellnessProfileStep2RequestModel(
          phoneNumber: phoneNumber,
          country: 'IN',
          focusAreas: List<String>.from(_selectedFocusAreas),
          coachingQualification: _selectedQualification ?? '',
          yearsOfExperience: years,
          practiceType: _selectedPracticeType ?? '',
          organisationName: organisationController.text.trim(),
          sessionFormats: _buildSessionFormatsList(),
          biography: biographyController.text.trim(),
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
            WellnessCoachingCredentialsScreen.routeName,
            arguments: WellnessCoachingCredentialsParams(
              phoneNumber: phoneNumber,
            ),
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save coaching details. Please try again.',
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
    organisationController.dispose();
    biographyController.dispose();
    super.dispose();
  }
}
