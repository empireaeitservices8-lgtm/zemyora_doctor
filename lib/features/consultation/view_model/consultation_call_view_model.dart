import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum LiveWorkspaceTab { history, notes, prescription }

enum LivePrescriptionStep { draft, addMedicine, reviewAndSign, sent }

class PrescribedMedicine {
  final String name;
  final String dose;
  final String frequency;
  final String timing;
  final String duration;
  final String anupana;
  final String route;

  const PrescribedMedicine({
    required this.name,
    required this.dose,
    required this.frequency,
    required this.timing,
    required this.duration,
    this.anupana = '',
    this.route = 'Oral',
  });

  String get summaryLine1 {
    final parts = [dose, frequency, duration].where((s) => s.isNotEmpty);
    return parts.isEmpty ? 'Dose, frequency & duration entered' : parts.join(' • ');
  }

  String get summaryLine2 {
    final parts = [
      timing,
      route,
      if (anupana.isNotEmpty && anupana != 'None') 'Anupana: $anupana',
    ].where((s) => s.isNotEmpty);
    return parts.isEmpty ? 'Anupana and timing recorded' : parts.join(' • ');
  }
}

class ConsultationCallViewModel extends ViewModel {
  static const List<String> frequencyOptions = [
    'Once daily',
    'Twice daily',
    'Three times daily',
    'At bedtime',
  ];

  static const List<String> timingOptions = [
    'Before food',
    'After food',
    'With meals',
    'Empty stomach',
  ];

  static const List<String> anupanaOptions = [
    'Warm water',
    'Honey',
    'Warm milk',
    'Ghee',
    'None',
  ];

  static const List<String> routeOptions = [
    'Oral',
    'Topical',
    'Nasal',
    'External',
  ];

  final PatientItem patient;
  final TextEditingController notesController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();

  // Add/Edit Medicine form controllers
  final TextEditingController medNameController = TextEditingController();
  final TextEditingController medDoseController = TextEditingController();
  final TextEditingController medDurationController = TextEditingController();

  String? _medFrequency;
  String? _medTiming;
  String? _medAnupana;
  String? _medRoute;
  int? _editingMedicineIndex;

  bool _isMuted = false;
  bool _isCameraOn = true;
  bool _isSpeakerOn = true;
  bool _isWorkspaceOpen = false;
  LiveWorkspaceTab _activeTab = LiveWorkspaceTab.prescription;
  LivePrescriptionStep _prescriptionStep = LivePrescriptionStep.draft;
  bool _isPrescriptionApproved = true;
  final List<PrescribedMedicine> _medicines = [];
  int _elapsedSeconds = 272; // 04:32 initial display
  Timer? _callTimer;

  ConsultationCallViewModel({required this.patient}) {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });
  }

  bool get isMuted => _isMuted;
  bool get isCameraOn => _isCameraOn;
  bool get isSpeakerOn => _isSpeakerOn;
  bool get isWorkspaceOpen => _isWorkspaceOpen;
  LiveWorkspaceTab get activeTab => _activeTab;
  LivePrescriptionStep get prescriptionStep => _prescriptionStep;
  bool get isPrescriptionApproved => _isPrescriptionApproved;
  List<PrescribedMedicine> get medicines => List.unmodifiable(_medicines);

  String? get medFrequency => _medFrequency;
  String? get medTiming => _medTiming;
  String? get medAnupana => _medAnupana;
  String? get medRoute => _medRoute;
  bool get canAddMedicine => medNameController.text.trim().isNotEmpty;

  String get formattedDuration {
    final minutes = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void openWorkspace(LiveWorkspaceTab tab) {
    _isWorkspaceOpen = true;
    _activeTab = tab;
    _prescriptionStep = LivePrescriptionStep.draft;
    notifyListeners();
  }

  void closeWorkspace() {
    _isWorkspaceOpen = false;
    _prescriptionStep = LivePrescriptionStep.draft;
    notifyListeners();
  }

  void setWorkspaceTab(LiveWorkspaceTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    _prescriptionStep = LivePrescriptionStep.draft;
    notifyListeners();
  }

  void openAddMedicine({int? editIndex}) {
    _editingMedicineIndex = editIndex;
    if (editIndex != null && editIndex >= 0 && editIndex < _medicines.length) {
      final m = _medicines[editIndex];
      medNameController.text = m.name;
      medDoseController.text = m.dose;
      medDurationController.text = m.duration;
      _medFrequency = m.frequency.isEmpty ? null : m.frequency;
      _medTiming = m.timing.isEmpty ? null : m.timing;
      _medAnupana = m.anupana.isEmpty ? null : m.anupana;
      _medRoute = m.route.isEmpty ? null : m.route;
    } else {
      medNameController.clear();
      medDoseController.clear();
      medDurationController.clear();
      _medFrequency = null;
      _medTiming = null;
      _medAnupana = null;
      _medRoute = null;
    }
    _prescriptionStep = LivePrescriptionStep.addMedicine;
    notifyListeners();
  }

  void setMedFrequency(String val) {
    _medFrequency = val;
    notifyListeners();
  }

  void setMedTiming(String val) {
    _medTiming = val;
    notifyListeners();
  }

  void setMedAnupana(String val) {
    _medAnupana = val;
    notifyListeners();
  }

  void setMedRoute(String val) {
    _medRoute = val;
    notifyListeners();
  }

  void onMedFormChanged(String _) {
    notifyListeners();
  }

  void saveMedicineToDraft() {
    if (!canAddMedicine) return;
    final med = PrescribedMedicine(
      name: medNameController.text.trim(),
      dose: medDoseController.text.trim(),
      frequency: _medFrequency ?? '',
      timing: _medTiming ?? '',
      duration: medDurationController.text.trim(),
      anupana: _medAnupana ?? '',
      route: _medRoute ?? 'Oral',
    );
    if (_editingMedicineIndex != null &&
        _editingMedicineIndex! < _medicines.length) {
      _medicines[_editingMedicineIndex!] = med;
    } else {
      _medicines.add(med);
    }
    _editingMedicineIndex = null;
    _prescriptionStep = LivePrescriptionStep.draft;
    notifyListeners();
  }

  void backToDraft() {
    _prescriptionStep = LivePrescriptionStep.draft;
    notifyListeners();
  }

  void openReviewAndSign() {
    if (_medicines.isEmpty) return;
    _prescriptionStep = LivePrescriptionStep.reviewAndSign;
    notifyListeners();
  }

  void togglePrescriptionApproval() {
    _isPrescriptionApproved = !_isPrescriptionApproved;
    notifyListeners();
  }

  void signAndSendPrescription(BuildContext context) {
    if (!_isPrescriptionApproved) return;
    _prescriptionStep = LivePrescriptionStep.sent;
    notifyListeners();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }

  void toggleCamera() {
    _isCameraOn = !_isCameraOn;
    notifyListeners();
  }

  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    notifyListeners();
  }

  void endCall(BuildContext context) {
    _callTimer?.cancel();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    notesController.dispose();
    instructionsController.dispose();
    medNameController.dispose();
    medDoseController.dispose();
    medDurationController.dispose();
    super.dispose();
  }
}
