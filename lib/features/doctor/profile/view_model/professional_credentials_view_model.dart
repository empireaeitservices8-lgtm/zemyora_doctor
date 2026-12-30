import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/professional_credentials_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/repository/profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class CredentialRecordSection {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<MapEntry<String, String>> details;

  const CredentialRecordSection({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.details,
  });
}

class ProfessionalCredentialsViewModel extends ViewModel {
  final ProfileRepository _repository;

  ProfessionalCredentialsModel? _credentials;
  CredentialsOptionsModel _options = const CredentialsOptionsModel();
  int? _expandedIndex;
  String? _errorMessage;
  String? _optionsError;
  bool _isLoadingOptions = false;
  bool _isSaving = false;

  ProfessionalCredentialsViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository() {
    fetchCredentials();
    fetchOptions();
  }

  ProfessionalCredentialsModel? get credentials => _credentials;
  CredentialsOptionsModel get options => _options;
  int? get expandedIndex => _expandedIndex;
  String? get errorMessage => _errorMessage;
  String? get optionsError => _optionsError;
  bool get isLoadingOptions => _isLoadingOptions;
  bool get isSaving => _isSaving;

  List<String> get primaryQualifications => _options.primaryQualifications;
  List<String> get additionalQualifications => _options.additionalQualifications;
  List<String> get specialisations => _options.specialisations;
  List<String> get practiceTypes => _options.practiceTypes;
  List<String> get registrationCouncils => _options.registrationCouncils;
  List<String> get countriesOfPractice => _options.countriesOfPractice;
  List<String> get authorisedJurisdictions => _options.authorisedJurisdictions;

  List<CredentialRecordSection> get sections {
    final q = _credentials?.qualifications;
    final reg = _credentials?.medicalRegistration;
    final intl = _credentials?.internationalCredentials;

    final qualParts = <String>[];
    if (q != null) {
      if (q.primaryQualification.isNotEmpty) {
        qualParts.add(q.primaryQualification);
      }
      if (q.specialisation.isNotEmpty) {
        qualParts.add(q.specialisation);
      }
      if (q.yearsOfExperience > 0) {
        qualParts.add('${q.yearsOfExperience} years');
      }
    }

    final regSubtitle = (reg != null && reg.registrationNumber.isNotEmpty)
        ? reg.registrationNumber
        : 'Registration details and documents';

    final intlParts = <String>[];
    if (intl != null) {
      if (intl.countryOfPractice.isNotEmpty) {
        intlParts.add(intl.countryOfPractice);
      }
      if (intl.additionalJurisdiction.isNotEmpty) {
        intlParts.add(intl.additionalJurisdiction);
      }
    }

    return [
      CredentialRecordSection(
        icon: Icons.school_outlined,
        title: 'Qualifications & experience',
        subtitle: qualParts.isNotEmpty
            ? qualParts.join(' • ')
            : 'Update your qualifications and practice',
        details: [
          MapEntry('Primary qualification', q?.primaryQualification ?? ''),
          MapEntry(
              'Additional qualification', q?.additionalQualifications ?? ''),
          MapEntry('Specialisation', q?.specialisation ?? ''),
          MapEntry(
            'Experience',
            q != null && q.yearsOfExperience > 0
                ? '${q.yearsOfExperience} years'
                : '',
          ),
        ],
      ),
      CredentialRecordSection(
        icon: Icons.verified_user_outlined,
        title: 'Medical registration',
        subtitle: regSubtitle,
        details: [
          MapEntry('Registration number', reg?.registrationNumber ?? ''),
          MapEntry('Council', reg?.registrationCouncil ?? ''),
          MapEntry('Validity', reg?.registrationValidity ?? ''),
        ],
      ),
      CredentialRecordSection(
        icon: Icons.language_rounded,
        title: 'International credentials',
        subtitle: intlParts.isNotEmpty
            ? intlParts.join(' • ')
            : 'Jurisdictions and authorisations',
        details: [
          MapEntry('Country of practice', intl?.countryOfPractice ?? ''),
          MapEntry(
              'Additional jurisdiction', intl?.additionalJurisdiction ?? ''),
          MapEntry('Status', _credentials?.verificationStatus ?? ''),
        ],
      ),
    ];
  }

  Future<void> fetchCredentials() async {
    if (isLoading) return;
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getDoctorCredentials(
        onSuccess: (data) {
          _credentials = data;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load professional credentials.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getDoctorCredentialsOptions(
        onSuccess: (data) {
          _options = data;
        },
        onError: (error) {
          _optionsError = error.message.isNotEmpty
              ? error.message
              : 'Failed to load options.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  Future<bool> updateCredentials(UpdateCredentialsRequestModel request) async {
    if (_isSaving) return false;
    _isSaving = true;
    notifyListeners();

    bool succeeded = false;
    try {
      await _repository.updateDoctorCredentials(
        request: request,
        onSuccess: (data) {
          _credentials = data;
          succeeded = true;
          showToast(
            data.message.isNotEmpty
                ? data.message
                : 'Professional credentials updated successfully.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to update professional credentials.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isSaving = false;
      notifyListeners();
    }
    return succeeded;
  }

  void toggleSection(int index) {
    _expandedIndex = _expandedIndex == index ? null : index;
    notifyListeners();
  }
}
