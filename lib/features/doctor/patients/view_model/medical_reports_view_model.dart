import 'package:url_launcher/url_launcher.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patient_reports_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/repository/patients_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class MedicalReportsViewModel extends ViewModel {
  final PatientItem patient;
  final PatientsRepository _repository;

  List<PatientReportItemModel> _reports = [];
  int _count = 0;
  String? _errorMessage;

  MedicalReportsViewModel({
    required this.patient,
    PatientsRepository? repository,
  }) : _repository = repository ?? PatientsRepository();

  List<PatientReportItemModel> get reports => List.unmodifiable(_reports);
  int get count => _count;
  String? get errorMessage => _errorMessage;

  String get subtitle => '${patient.name} • Patient uploads';

  Future<void> fetchReports() async {
    final id = patient.apiId;
    if (id == null) return;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getPatientReports(
        patientId: id,
        onSuccess: (response) {
          _reports = response.results;
          _count = response.count;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load medical reports.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openReport(PatientReportItemModel report) async {
    final rawUrl = report.downloadUrl.trim();
    if (rawUrl.isEmpty) {
      showToast('Report file URL is unavailable.', isError: true);
      return;
    }

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      showToast('Invalid report URL.', isError: true);
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        showToast('Unable to open ${report.title}.', isError: true);
      }
    } catch (_) {
      showToast('Unable to open ${report.title}.', isError: true);
    }
  }
}
