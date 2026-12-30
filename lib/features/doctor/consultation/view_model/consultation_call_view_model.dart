import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';
import 'package:zemyora_doctor/features/doctor/consultation/model/consultation_models.dart';
import 'package:zemyora_doctor/features/doctor/consultation/repository/consultation_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/services/agora_call_service.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum LiveWorkspaceTab { history, notes, prescription }

enum LivePrescriptionStep { draft, addMedicine, reviewAndSign, sent }

class ConsultationCallParams {
  final PatientItem patient;
  final int? appointmentId;
  final StartConsultationResponseModel? session;

  const ConsultationCallParams({
    required this.patient,
    this.appointmentId,
    this.session,
  });
}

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
    return parts.isEmpty
        ? 'Dose, frequency & duration entered'
        : parts.join(' • ');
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
  final PatientItem patient;
  final int? appointmentId;
  final StartConsultationResponseModel? session;
  final bool isAudioOnly;
  final AgoraCallService _agoraService;
  final ConsultationRepository _repository;

  PrescriptionOptionsModel _prescriptionOptions =
      const PrescriptionOptionsModel();
  bool _isLoadingOptions = false;
  bool _isSavingNotes = false;
  bool _isSendingPrescription = false;
  bool _isEndingCall = false;
  CreatePrescriptionResponseModel? _sentPrescription;
  String? _optionsError;

  final TextEditingController notesController = TextEditingController();
  final TextEditingController diagnosisController = TextEditingController();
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
  bool _isLocalJoined = false;
  int? _remoteUid;
  bool _isWorkspaceOpen = false;
  LiveWorkspaceTab _activeTab = LiveWorkspaceTab.prescription;
  LivePrescriptionStep _prescriptionStep = LivePrescriptionStep.draft;
  bool _isPrescriptionApproved = true;
  final List<PrescribedMedicine> _medicines = [];
  int _elapsedSeconds = 0;
  Timer? _callTimer;

  ConsultationCallViewModel({
    required this.patient,
    this.appointmentId,
    this.session,
    this.isAudioOnly = false,
    AgoraCallService? agoraService,
    ConsultationRepository? repository,
  })  : _agoraService = agoraService ?? AgoraCallService(),
        _repository = repository ?? ConsultationRepository() {
    if (isAudioOnly) {
      _isCameraOn = false;
    }
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });
    _initAgora();
    fetchPrescriptionOptions();
  }

  List<String> get frequencyOptions => _prescriptionOptions.frequencies;
  List<String> get timingOptions => _prescriptionOptions.timings;
  List<String> get anupanaOptions => _prescriptionOptions.anupanas;
  List<String> get routeOptions => _prescriptionOptions.routes;
  bool get isLoadingOptions => _isLoadingOptions;
  bool get isSavingNotes => _isSavingNotes;
  bool get isSendingPrescription => _isSendingPrescription;
  CreatePrescriptionResponseModel? get sentPrescription => _sentPrescription;
  String? get optionsError => _optionsError;

  Future<void> fetchPrescriptionOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getPrescriptionOptions(
        onSuccess: (options) {
          _prescriptionOptions = options;
        },
        onError: (error) {
          _optionsError = error.message.isNotEmpty
              ? error.message
              : 'Failed to load medicine options.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  Future<void> saveConsultationNotes() async {
    if (_isSavingNotes) return;
    final notesText = notesController.text.trim();
    if (notesText.isEmpty) {
      showToast('Please enter consultation notes first.', isError: true);
      return;
    }
    final targetId = appointmentId ?? session?.sessionId;
    if (targetId == null) {
      showToast('Appointment ID is missing.', isError: true);
      return;
    }

    _isSavingNotes = true;
    notifyListeners();

    try {
      await _repository.saveNotes(
        appointmentId: targetId,
        request: SaveConsultationNotesRequestModel(notes: notesText),
        onSuccess: (response) {
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Consultation notes saved.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save consultation notes.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isSavingNotes = false;
      notifyListeners();
    }
  }

  RtcEngine? get agoraEngine => _agoraService.engine;
  String get agoraChannelId =>
      session?.effectiveChannelName.isNotEmpty == true
          ? session!.effectiveChannelName
          : _agoraService.channelId;
  bool get isLocalJoined => _isLocalJoined;
  bool get isEndingCall => _isEndingCall;
  int? get remoteUid => _remoteUid;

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

  String get connectionStatusText {
    if (_remoteUid != null) return 'Connected • $formattedDuration';
    if (_isLocalJoined) return 'Waiting for patient • $formattedDuration';
    return 'Connected • $formattedDuration';
  }

  Future<void> _initAgora() async {
    final s = session;
    if (s == null || s.effectiveChannelName.isEmpty) return;

    await _agoraService.initializeAndJoin(
      channelId: s.effectiveChannelName,
      token: s.token,
      uid: s.uid,
      appIdOverride: s.appId,
      isAudioOnly: isAudioOnly,
      onJoinSuccess: (_, __) {
        _isLocalJoined = true;
        notifyListeners();
      },
      onRemoteUserJoined: (_, uid, __) {
        _remoteUid = uid;
        notifyListeners();
      },
      onRemoteUserOffline: (_, uid, __) {
        if (_remoteUid == uid) {
          _remoteUid = null;
          notifyListeners();
        }
      },
      onError: (_, msg) {
        if (msg.isNotEmpty) {
          showToast('Call error: $msg', isError: true);
        }
      },
    );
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

  Future<void> signAndSendPrescription(BuildContext context) async {
    if (!_isPrescriptionApproved || _isSendingPrescription) return;
    if (_medicines.isEmpty) {
      showToast('Please add at least one medicine.', isError: true);
      return;
    }

    final targetPatientId = patient.apiId ?? session?.patient?.id;
    if (targetPatientId == null) {
      showToast('Patient ID is missing.', isError: true);
      return;
    }

    final targetAppointmentId = appointmentId ?? session?.sessionId;

    _isSendingPrescription = true;
    notifyListeners();

    try {
      final request = CreatePrescriptionRequestModel(
        appointmentId: targetAppointmentId,
        diagnosis: diagnosisController.text.trim(),
        medicines: _medicines
            .map(
              (m) => PrescriptionMedicineItemModel(
                name: m.name,
                dose: m.dose,
                frequency: m.frequency,
                timing: m.timing,
                duration: m.duration,
                anupana: m.anupana,
                route: m.route,
              ),
            )
            .toList(),
        instructions: instructionsController.text.trim(),
      );

      await _repository.createPrescription(
        patientId: targetPatientId,
        request: request,
        onSuccess: (response) {
          _sentPrescription = response;
          _prescriptionStep = LivePrescriptionStep.sent;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Prescription sent successfully!',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to send prescription.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isSendingPrescription = false;
      notifyListeners();
    }
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _agoraService.setMuted(_isMuted);
    notifyListeners();
  }

  Future<void> toggleCamera() async {
    _isCameraOn = !_isCameraOn;
    await _agoraService.setCameraEnabled(_isCameraOn);
    notifyListeners();
  }

  Future<void> toggleSpeaker() async {
    _isSpeakerOn = !_isSpeakerOn;
    await _agoraService.setSpeakerphoneOn(_isSpeakerOn);
    notifyListeners();
  }

  Future<void> switchCamera() async {
    await _agoraService.switchCamera();
  }

  Future<void> endCall(BuildContext context) async {
    if (_isEndingCall) return;
    _isEndingCall = true;
    notifyListeners();

    _callTimer?.cancel();
    await _agoraService.dispose();

    final targetId = appointmentId ?? session?.sessionId;
    if (targetId != null) {
      try {
        await _repository.endConsultation(
          appointmentId: targetId,
          onSuccess: (response) {
            final msg = response.message.isNotEmpty
                ? response.message
                : 'Consultation ended.';
            showToast(
              response.duration.isNotEmpty
                  ? '$msg (${response.duration})'
                  : msg,
            );
          },
          onError: (error) {
            if (error.message.isNotEmpty) {
              showToast(error.message, isError: true);
            }
          },
        );
      } catch (_) {
        // Handled in onError callback
      }
    }

    _isEndingCall = false;
    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _agoraService.dispose();
    notesController.dispose();
    diagnosisController.dispose();
    instructionsController.dispose();
    medNameController.dispose();
    medDoseController.dispose();
    medDurationController.dispose();
    super.dispose();
  }
}
