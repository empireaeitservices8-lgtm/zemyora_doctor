import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class WaitingRoomViewModel extends ViewModel {
  final PatientItem patient;
  final bool isAudioOnly;

  bool _isMicEnabled = true;
  bool _isCameraEnabled = true;

  WaitingRoomViewModel({
    required this.patient,
    this.isAudioOnly = false,
  }) {
    if (isAudioOnly) {
      _isCameraEnabled = false;
    }
  }

  bool get isMicEnabled => _isMicEnabled;
  bool get isCameraEnabled => _isCameraEnabled;

  String get patientMeta =>
      '${patient.age} yrs • ${patient.gender} • ${patient.id}';

  String get readySubtitle {
    if (_isMicEnabled && _isCameraEnabled) {
      return 'Microphone and camera are ready.';
    } else if (_isMicEnabled) {
      return 'Microphone is ready. Camera is off.';
    } else if (_isCameraEnabled) {
      return 'Camera is ready. Microphone is muted.';
    }
    return 'Microphone and camera are turned off.';
  }

  void toggleMic() {
    _isMicEnabled = !_isMicEnabled;
    notifyListeners();
  }

  void toggleCamera() {
    _isCameraEnabled = !_isCameraEnabled;
    notifyListeners();
  }
}
