import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class MedicalHistoryViewModel extends ViewModel {
  final PatientItem patient;

  MedicalHistoryViewModel({required this.patient});

  String get subtitle => '${patient.name} • Patient-reported records';
}
