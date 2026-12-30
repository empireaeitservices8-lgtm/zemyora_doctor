import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patients_list_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/repository/patients_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum PatientFilter { all, recent, followUp }

class PatientItem {
  final int? apiId;
  final String id;
  final String name;
  final int age;
  final String gender;
  final String country;
  final String flagEmoji;
  final String prakriti;
  final String statusTag;
  final String lastConsultation;
  final bool hasAllergyAlert;
  final bool isRecent;
  final bool isFollowUp;
  final bool showInitialsOnly;
  final int reportsCount;
  final int consultationsCount;
  final int prescriptionsCount;

  const PatientItem({
    this.apiId,
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    this.country = '',
    this.flagEmoji = '🇮🇳',
    this.prakriti = '',
    required this.statusTag,
    required this.lastConsultation,
    this.hasAllergyAlert = false,
    this.isRecent = false,
    this.isFollowUp = false,
    this.showInitialsOnly = false,
    this.reportsCount = 0,
    this.consultationsCount = 0,
    this.prescriptionsCount = 0,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first.substring(0, 1).toUpperCase() : '?';
  }

  String get directorySubtitle {
    final parts = <String>[];
    if (age > 0) parts.add('$age yrs');
    if (country.isNotEmpty) parts.add(country);
    if (statusTag.isNotEmpty) parts.add(statusTag);
    return parts.join(' • ');
  }

  String get profileMeta {
    final parts = <String>[];
    if (age > 0) parts.add('$age yrs');
    if (gender.isNotEmpty) parts.add(gender);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(' • ');
  }
}

class PatientsViewModel extends ViewModel {
  final PatientsRepository _repository;
  final TextEditingController searchController = TextEditingController();

  PatientFilter _selectedFilter = PatientFilter.all;
  String _searchQuery = '';
  PatientsCountsModel _counts =
      const PatientsCountsModel(all: 0, recent: 0, followUp: 0);
  List<PatientItem> _patients = [];
  String? _errorMessage;

  PatientsViewModel({PatientsRepository? repository})
      : _repository = repository ?? PatientsRepository();

  PatientFilter get selectedFilter => _selectedFilter;
  String? get errorMessage => _errorMessage;
  int get allCount => _counts.all;
  int get recentCount => _counts.recent;
  int get followUpCount => _counts.followUp;

  String get _tabApiValue => switch (_selectedFilter) {
        PatientFilter.all => 'all',
        PatientFilter.recent => 'recent',
        PatientFilter.followUp => 'follow_up',
      };

  List<PatientItem> get filteredPatients {
    if (_searchQuery.isEmpty) return _patients;
    final q = _searchQuery.toLowerCase();
    return _patients
        .where(
          (patient) =>
              patient.name.toLowerCase().contains(q) ||
              patient.id.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> fetchPatients() async {
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getPatients(
        tab: _tabApiValue,
        onSuccess: (response) {
          _counts = response.counts;
          _patients = response.results.map(_mapToPatientItem).toList();
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load patients.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  PatientItem _mapToPatientItem(PatientSummaryApiModel item) {
    final parsedDate = DateTime.tryParse(item.lastVisitAt)?.toLocal();
    final lastVisitText = parsedDate != null
        ? DateFormat('d MMMM yyyy').format(parsedDate)
        : '';

    return PatientItem(
      apiId: item.id,
      id: item.patientCode.isNotEmpty
          ? item.patientCode
          : 'ZM-${item.id ?? 0}',
      name: item.fullName,
      age: item.age,
      gender: _formatGender(item.gender),
      country: _formatCountry(item.country),
      flagEmoji: _countryFlag(item.country),
      statusTag: item.visitLabel,
      lastConsultation: lastVisitText,
      isRecent: _selectedFilter == PatientFilter.recent,
      isFollowUp: item.visitLabel.toLowerCase().contains('follow'),
      showInitialsOnly: true,
    );
  }

  void setFilter(PatientFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
    fetchPatients();
  }

  void onSearchChanged(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  static String _formatGender(String raw) {
    switch (raw.toUpperCase()) {
      case 'FEMALE':
        return 'Female';
      case 'MALE':
        return 'Male';
      case 'OTHER':
        return 'Other';
      default:
        return raw;
    }
  }

  static String _formatCountry(String code) {
    switch (code.toUpperCase()) {
      case 'IN':
        return 'India';
      case 'US':
        return 'United States';
      case 'AE':
        return 'UAE';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'SG':
        return 'Singapore';
      case 'AU':
        return 'Australia';
      default:
        return code;
    }
  }

  static String _countryFlag(String code) {
    switch (code.toUpperCase()) {
      case 'IN':
        return '🇮🇳';
      case 'US':
        return '🇺🇸';
      case 'AE':
        return '🇦🇪';
      case 'GB':
      case 'UK':
        return '🇬🇧';
      case 'SG':
        return '🇸🇬';
      case 'AU':
        return '🇦🇺';
      default:
        return '🌐';
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
