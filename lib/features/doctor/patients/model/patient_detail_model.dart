class PatientDetailModel {
  final int? id;
  final String patientCode;
  final String fullName;
  final int age;
  final String gender;
  final String country;
  final String visitLabel;
  final String prakriti;
  final bool allergyAlert;
  final String allergies;
  final String lastConsultationDate;
  final PatientOverviewModel overview;
  final PatientHistoryModel history;
  final List<PatientVaultItemModel> vault;

  const PatientDetailModel({
    this.id,
    required this.patientCode,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.country,
    required this.visitLabel,
    required this.prakriti,
    required this.allergyAlert,
    required this.allergies,
    required this.lastConsultationDate,
    required this.overview,
    required this.history,
    required this.vault,
  });

  factory PatientDetailModel.fromJson(Map<dynamic, dynamic> json) {
    final rawVault = json['vault'];
    final vaultList = rawVault is List
        ? rawVault
            .whereType<Map>()
            .map((e) => PatientVaultItemModel.fromJson(e))
            .toList()
        : <PatientVaultItemModel>[];

    return PatientDetailModel(
      id: _parseNullableInt(json['id']),
      patientCode: json['patient_code']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      age: _parseInt(json['age']),
      gender: json['gender']?.toString() ?? '',
      country: json['country']?.toString() ?? 'IN',
      visitLabel: json['visit_label']?.toString() ?? '',
      prakriti: json['prakriti']?.toString() ?? '',
      allergyAlert: json['allergy_alert'] == true,
      allergies: json['allergies']?.toString() ?? '',
      lastConsultationDate: json['last_consultation_date']?.toString() ?? '',
      overview: json['overview'] is Map
          ? PatientOverviewModel.fromJson(json['overview'] as Map)
          : const PatientOverviewModel(),
      history: json['history'] is Map
          ? PatientHistoryModel.fromJson(json['history'] as Map)
          : const PatientHistoryModel(),
      vault: vaultList,
    );
  }
}

class PatientOverviewModel {
  final int reports;
  final int completedAppointments;
  final int prescriptions;
  final bool hasActiveTreatmentPlan;

  const PatientOverviewModel({
    this.reports = 0,
    this.completedAppointments = 0,
    this.prescriptions = 0,
    this.hasActiveTreatmentPlan = false,
  });

  factory PatientOverviewModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientOverviewModel(
      reports: _parseInt(json['reports']),
      completedAppointments: _parseInt(json['completed_appointments']),
      prescriptions: _parseInt(json['prescriptions']),
      hasActiveTreatmentPlan: json['has_active_treatment_plan'] == true,
    );
  }
}

class PatientHistoryModel {
  final List<PatientHistoryConsultationModel> consultations;
  final List<dynamic> prescriptions;
  final List<dynamic> treatmentPlans;

  const PatientHistoryModel({
    this.consultations = const [],
    this.prescriptions = const [],
    this.treatmentPlans = const [],
  });

  factory PatientHistoryModel.fromJson(Map<dynamic, dynamic> json) {
    final rawConsults = json['consultations'];
    final consultList = rawConsults is List
        ? rawConsults
            .whereType<Map>()
            .map((e) => PatientHistoryConsultationModel.fromJson(e))
            .toList()
        : <PatientHistoryConsultationModel>[];

    return PatientHistoryModel(
      consultations: consultList,
      prescriptions:
          json['prescriptions'] is List ? json['prescriptions'] as List : [],
      treatmentPlans:
          json['treatment_plans'] is List ? json['treatment_plans'] as List : [],
    );
  }
}

class PatientHistoryConsultationModel {
  final int? id;
  final String bookingCode;
  final String mode;
  final String visitType;
  final String status;
  final String startAtUtc;

  const PatientHistoryConsultationModel({
    this.id,
    required this.bookingCode,
    required this.mode,
    required this.visitType,
    required this.status,
    required this.startAtUtc,
  });

  factory PatientHistoryConsultationModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientHistoryConsultationModel(
      id: _parseNullableInt(json['id']),
      bookingCode: json['booking_code']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'VIDEO',
      visitType: json['visit_type']?.toString() ?? 'FOLLOW_UP',
      status: json['status']?.toString() ?? 'COMPLETED',
      startAtUtc: json['start_at_utc']?.toString() ?? '',
    );
  }
}

class PatientVaultItemModel {
  final int? id;
  final String title;
  final String mimeType;
  final int sizeBytes;
  final String uploadedAt;
  final String downloadUrl;

  const PatientVaultItemModel({
    this.id,
    required this.title,
    required this.mimeType,
    required this.sizeBytes,
    required this.uploadedAt,
    required this.downloadUrl,
  });

  bool get isPdf => mimeType.toLowerCase().contains('pdf') ||
      title.toLowerCase().endsWith('.pdf');

  String get formattedSize {
    if (sizeBytes <= 0) return '';
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  factory PatientVaultItemModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientVaultItemModel(
      id: _parseNullableInt(json['id']),
      title: json['title']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
      sizeBytes: _parseInt(json['size_bytes']),
      uploadedAt: json['uploaded_at']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString() ?? '',
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _parseNullableInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
}
