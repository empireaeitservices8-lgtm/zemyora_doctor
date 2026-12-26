import 'package:flutter/material.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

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
  int? _expandedIndex;

  int? get expandedIndex => _expandedIndex;

  final List<CredentialRecordSection> sections = const [
    CredentialRecordSection(
      icon: Icons.school_outlined,
      title: 'Qualifications & experience',
      subtitle: 'BAMS • Ayurveda • 12 years',
      details: [
        MapEntry('Primary qualification', 'BAMS'),
        MapEntry('Additional qualification', 'MD Ayurveda'),
        MapEntry('Specialisation', 'Ayurveda physician'),
        MapEntry('Experience', '12 years'),
      ],
    ),
    CredentialRecordSection(
      icon: Icons.verified_user_outlined,
      title: 'Medical registration',
      subtitle: 'Registration details and documents',
      details: [
        MapEntry('Registration number', 'TCMC-AY-18420'),
        MapEntry('Council', 'Travancore-Cochin Medical Council'),
        MapEntry('Validity', '31 Dec 2028'),
      ],
    ),
    CredentialRecordSection(
      icon: Icons.language_rounded,
      title: 'International credentials',
      subtitle: 'Jurisdictions and authorisations',
      details: [
        MapEntry('Country of practice', 'India'),
        MapEntry('Additional jurisdiction', 'United Arab Emirates (DHA)'),
        MapEntry('Status', 'Verified'),
      ],
    ),
  ];

  void toggleSection(int index) {
    _expandedIndex = _expandedIndex == index ? null : index;
    notifyListeners();
  }
}
