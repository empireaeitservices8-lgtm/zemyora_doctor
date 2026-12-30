import 'package:zemyora_doctor/features/doctor/patients/model/patient_consultations_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/repository/patients_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum ConsultationHistoryFilter { all, initial, followUp }

class ConsultationHistoryViewModel extends ViewModel {
  final PatientItem patient;
  final PatientsRepository _repository;

  ConsultationHistoryFilter _filter = ConsultationHistoryFilter.all;
  List<PatientConsultationItemModel> _visits = [];
  PatientConsultationCountsModel _counts =
      const PatientConsultationCountsModel();
  int _totalVisits = 0;
  String _patientName = '';
  String? _errorMessage;

  ConsultationHistoryViewModel({
    required this.patient,
    PatientsRepository? repository,
  }) : _repository = repository ?? PatientsRepository();

  ConsultationHistoryFilter get filter => _filter;
  List<PatientConsultationItemModel> get visits => List.unmodifiable(_visits);
  int get allCount => _counts.all;
  int get initialCount => _counts.initial;
  int get followUpCount => _counts.followUp;
  int get totalVisits => _totalVisits;
  String? get errorMessage => _errorMessage;

  String get _tabApiValue => switch (_filter) {
        ConsultationHistoryFilter.all => 'all',
        ConsultationHistoryFilter.initial => 'initial',
        ConsultationHistoryFilter.followUp => 'follow_up',
      };

  String get subtitle {
    final name = _patientName.isNotEmpty ? _patientName : patient.name;
    final count = _totalVisits > 0 ? _totalVisits : _counts.all;
    final label = count == 1 ? 'visit' : 'visits';
    return '$name • $count $label';
  }

  void setFilter(ConsultationHistoryFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
    fetchConsultations();
  }

  Future<void> fetchConsultations() async {
    final id = patient.apiId;
    if (id == null) return;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getPatientConsultations(
        patientId: id,
        tab: _tabApiValue,
        onSuccess: (response) {
          _visits = response.results;
          _counts = response.counts;
          _totalVisits = response.totalVisits;
          if (response.patientName.isNotEmpty) {
            _patientName = response.patientName;
          }
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load consultation history.';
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
