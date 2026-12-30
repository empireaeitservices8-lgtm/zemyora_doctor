import 'package:zemyora_doctor/features/doctor/patients/model/patient_medical_history_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/repository/patients_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class MedicalHistoryViewModel extends ViewModel {
  final PatientItem patient;
  final PatientsRepository _repository;

  PatientMedicalHistoryModel? _medicalHistory;
  String? _errorMessage;

  MedicalHistoryViewModel({
    required this.patient,
    PatientsRepository? repository,
  }) : _repository = repository ?? PatientsRepository();

  PatientMedicalHistoryModel? get medicalHistory => _medicalHistory;
  String? get errorMessage => _errorMessage;

  String get patientName => _medicalHistory?.patientName.isNotEmpty == true
      ? _medicalHistory!.patientName
      : patient.name;

  String get patientCode => _medicalHistory?.patientCode.isNotEmpty == true
      ? _medicalHistory!.patientCode
      : patient.id;

  String get subtitle {
    final parts = <String>[
      patientName,
      if (patientCode.isNotEmpty) patientCode,
      'Patient-reported records',
    ];
    return parts.join(' • ');
  }

  bool get showAllergyBanner =>
      _medicalHistory != null
          ? _medicalHistory!.hasAllergies
          : patient.hasAllergyAlert;

  bool get isAllergyVerified => _medicalHistory?.allergyStatusVerified ?? false;

  String get allergiesText {
    final text = _medicalHistory?.allergies.trim() ?? '';
    return text.isNotEmpty ? text : 'Reported allergy • confirm with patient.';
  }

  String get currentConcerns => _medicalHistory?.currentConcerns.trim() ?? '';

  String get currentMedications =>
      _medicalHistory?.currentMedications.trim() ?? '';

  String get chronicConditions =>
      _medicalHistory?.chronicConditions.trim() ?? '';

  String get lifestyleNotes => _medicalHistory?.lifestyleNotes.trim() ?? '';

  String get prakritiDisplay {
    final fromApi = _medicalHistory?.formattedPrakriti ?? '';
    return fromApi.isNotEmpty ? fromApi : patient.prakriti;
  }

  Future<void> fetchMedicalHistory() async {
    final id = patient.apiId;
    if (id == null) return;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getPatientMedicalHistory(
        patientId: id,
        onSuccess: (response) {
          _medicalHistory = response;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load medical history.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
