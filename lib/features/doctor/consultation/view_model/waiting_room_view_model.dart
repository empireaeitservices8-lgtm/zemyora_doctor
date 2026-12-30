import 'dart:async';

import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/waiting_room_status_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/repository/appointments_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WaitingRoomViewModel extends ViewModel {
  static const int _pollIntervalMs = 5000;
  static const int _connectDelayMs = 2000;
  static const int _tickMs = 100;

  final AppointmentsRepository _repository;
  final PatientItem patient;
  final int? appointmentId;
  final bool isAudioOnly;
  final void Function(StartConsultationResponseModel session)? onAutoJoinCall;

  StartConsultationResponseModel? _session;
  WaitingRoomStatusModel? _waitingStatus;
  Timer? _progressTimer;
  Timer? _connectTimer;

  int _elapsedTickMs = 0;
  double _loaderProgress = 0.0;
  bool _isCheckingStatus = false;
  bool _isConnectingToCall = false;
  bool _hasTriggeredAutoJoin = false;
  bool _isMicEnabled = true;
  bool _isCameraEnabled = true;

  WaitingRoomViewModel({
    required this.patient,
    this.appointmentId,
    this.isAudioOnly = false,
    StartConsultationResponseModel? initialSession,
    this.onAutoJoinCall,
    AppointmentsRepository? repository,
  })  : _session = initialSession,
        _repository = repository ?? AppointmentsRepository() {
    if (isAudioOnly) {
      _isCameraEnabled = false;
    }
    if (appointmentId != null) {
      _startWaitingRoomPolling();
    }
  }

  bool get isMicEnabled => _isMicEnabled;
  bool get isCameraEnabled => _isCameraEnabled;
  StartConsultationResponseModel? get session => _session;
  WaitingRoomStatusModel? get waitingStatus => _waitingStatus;
  bool get patientJoined => _waitingStatus?.patientJoined ?? false;
  bool get readyForCall => _waitingStatus?.readyForCall ?? false;
  bool get isCheckingStatus => _isCheckingStatus;
  bool get isConnectingToCall => _isConnectingToCall;
  double get loaderProgress => _loaderProgress;

  String get waitingStatusTitle {
    if (_isConnectingToCall ||
        _waitingStatus?.waitingStatus == 'CALL_STARTED') {
      return 'Connecting to call...';
    }
    if (patientJoined) {
      return 'Patient is waiting';
    }
    return 'You are in the room';
  }

  String get waitingStatusMessage {
    final msg = _waitingStatus?.message.trim() ?? '';
    if (msg.isNotEmpty) return msg;
    return 'Waiting for patient to join.';
  }

  String get loaderCaption {
    if (_isConnectingToCall) {
      return 'Joining consultation in 2 seconds...';
    }
    if (_isCheckingStatus) {
      return 'Checking room status...';
    }
    final remainingSec =
        ((_pollIntervalMs - _elapsedTickMs) / 1000).ceil().clamp(1, 5);
    return 'Checking again in ${remainingSec}s...';
  }

  String get patientMeta =>
      '${patient.age} yrs • ${patient.gender} • ${patient.id}';

  void _startWaitingRoomPolling() {
    // Immediate first POST /waiting-room/ call
    checkWaitingRoomStatus();

    // Smooth 5-second progress bar loader; triggers next API call every 5s
    _progressTimer?.cancel();
    _elapsedTickMs = 0;
    _loaderProgress = 0.0;

    _progressTimer = Timer.periodic(
      const Duration(milliseconds: _tickMs),
      (_) {
        if (_isConnectingToCall || _hasTriggeredAutoJoin) {
          _progressTimer?.cancel();
          return;
        }
        if (_isCheckingStatus) return;

        _elapsedTickMs += _tickMs;
        _loaderProgress = (_elapsedTickMs / _pollIntervalMs).clamp(0.0, 1.0);
        notifyListeners();

        if (_elapsedTickMs >= _pollIntervalMs) {
          _elapsedTickMs = 0;
          _loaderProgress = 0.0;
          checkWaitingRoomStatus();
        }
      },
    );
  }

  Future<void> checkWaitingRoomStatus() async {
    if (appointmentId == null || _isCheckingStatus || _hasTriggeredAutoJoin) {
      return;
    }
    _isCheckingStatus = true;
    notifyListeners();

    try {
      await _repository.getWaitingRoomStatus(
        appointmentId: appointmentId!,
        onSuccess: (status) {
          _waitingStatus = status;

          if (status.readyForCall && status.call != null) {
            _session = status.call;
            _beginTwoSecondJoinCountdown(status.call!, status.message);
          } else if (status.waitingStatus == 'PATIENT_WAITING' &&
              status.patientJoined) {
            // Patient arrived first; re-check after 2s so doctor joins smoothly
            _scheduleDoctorJoinAfterTwoSeconds();
          }
        },
        onError: (_) {
          // Silently retry on next 5-second bar cycle
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isCheckingStatus = false;
      notifyListeners();
    }
  }

  void _scheduleDoctorJoinAfterTwoSeconds() {
    if (_connectTimer != null || _hasTriggeredAutoJoin) return;
    _progressTimer?.cancel();
    _isConnectingToCall = true;
    _loaderProgress = 0.0;
    notifyListeners();

    int elapsed = 0;
    _connectTimer = Timer.periodic(
      const Duration(milliseconds: _tickMs),
      (timer) {
        elapsed += _tickMs;
        _loaderProgress = (elapsed / _connectDelayMs).clamp(0.0, 1.0);
        notifyListeners();

        if (elapsed >= _connectDelayMs) {
          timer.cancel();
          _connectTimer = null;
          _isConnectingToCall = false;
          // Call POST /waiting-room/ to confirm doctor_joined + get call room/token
          checkWaitingRoomStatus();
        }
      },
    );
  }

  void _beginTwoSecondJoinCountdown(
    StartConsultationResponseModel callSession,
    String message,
  ) {
    if (_hasTriggeredAutoJoin) return;
    _hasTriggeredAutoJoin = true;
    _progressTimer?.cancel();
    _connectTimer?.cancel();

    _isConnectingToCall = true;
    _loaderProgress = 0.0;
    notifyListeners();

    showToast(
      message.isNotEmpty ? message : 'Connecting to call...',
    );

    int elapsed = 0;
    _connectTimer = Timer.periodic(
      const Duration(milliseconds: _tickMs),
      (timer) {
        elapsed += _tickMs;
        _loaderProgress = (elapsed / _connectDelayMs).clamp(0.0, 1.0);
        notifyListeners();

        if (elapsed >= _connectDelayMs) {
          timer.cancel();
          _connectTimer = null;
          onAutoJoinCall?.call(callSession);
        }
      },
    );
  }

  void toggleMic() {
    _isMicEnabled = !_isMicEnabled;
    notifyListeners();
  }

  void toggleCamera() {
    _isCameraEnabled = !_isCameraEnabled;
    notifyListeners();
  }

  Future<StartConsultationResponseModel?> startAndJoinConsultation() async {
    if (_session != null) return _session;
    if (appointmentId == null) {
      return null;
    }
    if (isLoading) return null;

    isLoading = true;
    notifyListeners();

    StartConsultationResponseModel? result;
    try {
      await _repository.startConsultation(
        appointmentId: appointmentId!,
        request: StartConsultationRequestModel(
          mode: isAudioOnly ? 'AUDIO' : 'VIDEO',
        ),
        onSuccess: (response) {
          _session = response;
          result = response;
          _progressTimer?.cancel();
          _connectTimer?.cancel();
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Consultation started.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to start consultation.',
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
    return result;
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _connectTimer?.cancel();
    super.dispose();
  }
}
