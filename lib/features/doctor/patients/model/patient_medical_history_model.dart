class PatientMedicalHistoryModel {
  final int? patientId;
  final String patientCode;
  final String patientName;
  final bool allergyStatusVerified;
  final String allergies;
  final String currentConcerns;
  final String currentMedications;
  final String chronicConditions;
  final String lifestyleNotes;
  final String prakriti;

  const PatientMedicalHistoryModel({
    this.patientId,
    this.patientCode = '',
    this.patientName = '',
    this.allergyStatusVerified = false,
    this.allergies = '',
    this.currentConcerns = '',
    this.currentMedications = '',
    this.chronicConditions = '',
    this.lifestyleNotes = '',
    this.prakriti = '',
  });

  factory PatientMedicalHistoryModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientMedicalHistoryModel(
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse(json['patient_id']?.toString() ?? ''),
      patientCode: json['patient_code']?.toString() ?? '',
      patientName: json['patient_name']?.toString() ?? '',
      allergyStatusVerified: json['allergy_status_verified'] == true,
      allergies: json['allergies']?.toString() ?? '',
      currentConcerns: json['current_concerns']?.toString() ?? '',
      currentMedications: json['current_medications']?.toString() ?? '',
      chronicConditions: json['chronic_conditions']?.toString() ?? '',
      lifestyleNotes: json['lifestyle_notes']?.toString() ?? '',
      prakriti: json['prakriti']?.toString() ?? '',
    );
  }

  bool get hasAllergies => allergies.trim().isNotEmpty;

  String get formattedPrakriti {
    final trimmed = prakriti.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split(RegExp(r'[_\s-]+'))
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join('-');
  }
}
