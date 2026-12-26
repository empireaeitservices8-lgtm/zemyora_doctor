import 'package:flutter/material.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum PatientFilter { all, recent, followUp }

class PatientItem {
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
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    this.country = 'India',
    this.flagEmoji = '🇮🇳',
    this.prakriti = 'Vata-Pitta',
    required this.statusTag,
    required this.lastConsultation,
    this.hasAllergyAlert = true,
    this.isRecent = false,
    this.isFollowUp = false,
    this.showInitialsOnly = false,
    this.reportsCount = 2,
    this.consultationsCount = 3,
    this.prescriptionsCount = 2,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.substring(0, 1).toUpperCase();
  }

  String get directorySubtitle => '$age yrs • $country • $statusTag';
  String get profileMeta => '$age yrs • $gender • $country';
}

class PatientsViewModel extends ViewModel {
  final TextEditingController searchController = TextEditingController();

  PatientFilter _selectedFilter = PatientFilter.all;
  String _searchQuery = '';

  final List<PatientItem> _allPatients = const [
    PatientItem(
      id: 'ZM-P102',
      name: 'Anjali Pillai',
      age: 34,
      gender: 'Female',
      country: 'India',
      flagEmoji: '🇮🇳',
      prakriti: 'Vata-Pitta',
      statusTag: 'Follow-up',
      lastConsultation: '17 December',
      hasAllergyAlert: true,
      isRecent: true,
      isFollowUp: true,
      reportsCount: 2,
      consultationsCount: 3,
      prescriptionsCount: 2,
    ),
    PatientItem(
      id: 'ZM-P108',
      name: 'Rahul Menon',
      age: 41,
      gender: 'Male',
      country: 'UAE',
      flagEmoji: '🇦🇪',
      prakriti: 'Pitta-Kapha',
      statusTag: 'Review required',
      lastConsultation: '14 December',
      hasAllergyAlert: false,
      isRecent: true,
      isFollowUp: false,
      reportsCount: 1,
      consultationsCount: 2,
      prescriptionsCount: 1,
    ),
    PatientItem(
      id: 'ZM-P115',
      name: 'Nisha Thomas',
      age: 28,
      gender: 'Female',
      country: 'India',
      flagEmoji: '🇮🇳',
      prakriti: 'Vata-Kapha',
      statusTag: 'Initial visit',
      lastConsultation: '24 December',
      hasAllergyAlert: false,
      isRecent: true,
      isFollowUp: false,
      reportsCount: 1,
      consultationsCount: 1,
      prescriptionsCount: 1,
    ),
  ];

  PatientFilter get selectedFilter => _selectedFilter;

  List<PatientItem> get filteredPatients {
    return _allPatients.where((patient) {
      final matchesFilter = switch (_selectedFilter) {
        PatientFilter.all => true,
        PatientFilter.recent => patient.isRecent,
        PatientFilter.followUp => patient.isFollowUp,
      };
      if (!matchesFilter) return false;

      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return patient.name.toLowerCase().contains(q) ||
          patient.id.toLowerCase().contains(q);
    }).toList();
  }

  void setFilter(PatientFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  void onSearchChanged(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
