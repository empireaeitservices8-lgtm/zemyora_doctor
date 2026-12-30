import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patient_detail_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/repository/patients_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum PatientProfileTab { overview, history, vault }

class PatientProfileViewModel extends ViewModel {
  final PatientItem patient;
  final PatientsRepository _repository;

  PatientProfileTab _selectedTab = PatientProfileTab.overview;
  PatientDetailModel? _detail;
  String? _errorMessage;

  PatientProfileViewModel({
    required this.patient,
    PatientsRepository? repository,
  }) : _repository = repository ?? PatientsRepository() {
    if (patient.apiId != null) {
      fetchPatientDetail();
    }
  }

  PatientProfileTab get selectedTab => _selectedTab;
  PatientDetailModel? get detail => _detail;
  String? get errorMessage => _errorMessage;

  String get patientCode =>
      (_detail?.patientCode.isNotEmpty == true)
          ? _detail!.patientCode
          : patient.id;

  String get fullName =>
      (_detail?.fullName.isNotEmpty == true)
          ? _detail!.fullName
          : patient.name;

  int get age => _detail?.age ?? patient.age;

  String get gender => _detail?.gender.isNotEmpty == true
      ? _formatGender(_detail!.gender)
      : patient.gender;

  String get country => _detail?.country.isNotEmpty == true
      ? _formatCountry(_detail!.country)
      : patient.country;

  String get flagEmoji => _detail?.country.isNotEmpty == true
      ? _countryFlag(_detail!.country)
      : patient.flagEmoji;

  String get profileMeta {
    final parts = <String>[];
    if (age > 0) parts.add('$age yrs');
    if (gender.isNotEmpty) parts.add(gender);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(' • ');
  }

  String get visitLabel =>
      (_detail?.visitLabel.isNotEmpty == true)
          ? _detail!.visitLabel
          : patient.statusTag;

  String get prakriti =>
      (_detail?.prakriti.isNotEmpty == true)
          ? _detail!.prakriti
          : patient.prakriti;

  bool get hasAllergyAlert => _detail?.allergyAlert ?? patient.hasAllergyAlert;

  String get allergiesBannerSubtitle {
    final allergies = _detail?.allergies.trim() ?? '';
    if (allergies.isNotEmpty) {
      return '$allergies • check medical history.';
    }
    return 'Patient-reported allergy • check medical history.';
  }

  int get reportsCount => _detail?.overview.reports ?? patient.reportsCount;

  int get completedAppointmentsCount =>
      _detail?.overview.completedAppointments ?? patient.consultationsCount;

  int get prescriptionsCount =>
      _detail?.overview.prescriptions ?? patient.prescriptionsCount;

  bool get hasActiveTreatmentPlan =>
      _detail?.overview.hasActiveTreatmentPlan ?? false;

  List<PatientHistoryConsultationModel> get consultations =>
      _detail?.history.consultations ?? const [];

  List<PatientVaultItemModel> get vaultItems => _detail?.vault ?? const [];

  PatientItem get enrichedPatient => PatientItem(
        apiId: _detail?.id ?? patient.apiId,
        id: patientCode,
        name: fullName,
        age: age,
        gender: gender,
        country: country,
        flagEmoji: flagEmoji,
        prakriti: prakriti,
        statusTag: visitLabel,
        lastConsultation: formatIsoDate(_detail?.lastConsultationDate ?? ''),
        hasAllergyAlert: hasAllergyAlert,
        reportsCount: reportsCount,
        consultationsCount: completedAppointmentsCount,
        prescriptionsCount: prescriptionsCount,
      );

  Future<void> fetchPatientDetail() async {
    final id = patient.apiId;
    if (id == null || isLoading) return;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getPatientDetail(
        patientId: id,
        onSuccess: (data) {
          _detail = data;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load patient details.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setTab(PatientProfileTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  static String formatIsoDate(String iso) {
    if (iso.isEmpty) return '';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    return DateFormat('d MMMM yyyy').format(parsed);
  }

  static String formatVisitType(String raw) {
    switch (raw.toUpperCase()) {
      case 'FOLLOW_UP':
        return 'Follow-up consultation';
      case 'INITIAL':
        return 'Initial consultation';
      default:
        return raw;
    }
  }

  static String _formatGender(String raw) {
    switch (raw.toUpperCase()) {
      case 'FEMALE':
        return 'Female';
      case 'MALE':
        return 'Male';
      case 'OTHER':
        return 'Other';
      default:
        return raw;
    }
  }

  static String _formatCountry(String code) {
    switch (code.toUpperCase()) {
      case 'IN':
        return 'India';
      case 'US':
        return 'United States';
      case 'AE':
        return 'UAE';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'SG':
        return 'Singapore';
      case 'AU':
        return 'Australia';
      default:
        return code;
    }
  }

  static String _countryFlag(String code) {
    switch (code.toUpperCase()) {
      case 'IN':
        return '🇮🇳';
      case 'US':
        return '🇺🇸';
      case 'AE':
        return '🇦🇪';
      case 'GB':
      case 'UK':
        return '🇬🇧';
      case 'SG':
        return '🇸🇬';
      case 'AU':
        return '🇦🇺';
      default:
        return '🌐';
    }
  }
}
