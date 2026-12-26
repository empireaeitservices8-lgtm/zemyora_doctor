import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum ConsultationHistoryFilter { all, initial, followUp }

class ConsultationHistoryItem {
  final String date;
  final String subtitle;
  final IconData icon;
  final bool isFollowUp;

  const ConsultationHistoryItem({
    required this.date,
    required this.subtitle,
    required this.icon,
    required this.isFollowUp,
  });
}

class ConsultationHistoryViewModel extends ViewModel {
  final PatientItem patient;
  ConsultationHistoryFilter _filter = ConsultationHistoryFilter.all;

  ConsultationHistoryViewModel({required this.patient});

  final List<ConsultationHistoryItem> _allVisits = const [
    ConsultationHistoryItem(
      date: '24 Dec 2026',
      subtitle: 'Follow-up • video • Documentation pending',
      icon: Icons.videocam_outlined,
      isFollowUp: true,
    ),
    ConsultationHistoryItem(
      date: '17 Dec 2026',
      subtitle: 'Initial visit • video • Completed',
      icon: Icons.check_rounded,
      isFollowUp: false,
    ),
    ConsultationHistoryItem(
      date: '03 Dec 2026',
      subtitle: 'Initial consult • audio • Completed',
      icon: Icons.call_outlined,
      isFollowUp: false,
    ),
  ];

  ConsultationHistoryFilter get filter => _filter;
  String get subtitle => '${patient.name} • ${_allVisits.length} visits';

  List<ConsultationHistoryItem> get filteredVisits {
    return switch (_filter) {
      ConsultationHistoryFilter.all => _allVisits,
      ConsultationHistoryFilter.initial =>
        _allVisits.where((v) => !v.isFollowUp).toList(),
      ConsultationHistoryFilter.followUp =>
        _allVisits.where((v) => v.isFollowUp).toList(),
    };
  }

  void setFilter(ConsultationHistoryFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }
}
