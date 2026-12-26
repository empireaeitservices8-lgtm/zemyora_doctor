import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class MedicalReportItem {
  final String title;
  final String subtitle;

  const MedicalReportItem({
    required this.title,
    required this.subtitle,
  });
}

class MedicalReportsViewModel extends ViewModel {
  final PatientItem patient;

  MedicalReportsViewModel({required this.patient});

  String get subtitle => '${patient.name} • Patient uploads';

  final List<MedicalReportItem> reports = const [
    MedicalReportItem(
      title: 'Blood test report',
      subtitle: 'PDF • 22 Dec • Patient uploaded',
    ),
    MedicalReportItem(
      title: 'Previous medical record',
      subtitle: 'PDF • 17 Dec • Patient uploaded',
    ),
  ];
}
