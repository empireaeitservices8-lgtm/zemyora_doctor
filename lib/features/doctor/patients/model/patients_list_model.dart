class PatientsListResponseModel {
  final String tab;
  final PatientsCountsModel counts;
  final int count;
  final List<PatientSummaryApiModel> results;

  const PatientsListResponseModel({
    required this.tab,
    required this.counts,
    required this.count,
    required this.results,
  });

  factory PatientsListResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawResults = json['results'];
    final list = rawResults is List
        ? rawResults
            .whereType<Map>()
            .map((e) => PatientSummaryApiModel.fromJson(e))
            .toList()
        : <PatientSummaryApiModel>[];

    return PatientsListResponseModel(
      tab: json['tab']?.toString() ?? 'all',
      counts: json['counts'] is Map
          ? PatientsCountsModel.fromJson(json['counts'] as Map)
          : const PatientsCountsModel(all: 0, recent: 0, followUp: 0),
      count: _parseInt(json['count']),
      results: list,
    );
  }
}

class PatientsCountsModel {
  final int all;
  final int recent;
  final int followUp;

  const PatientsCountsModel({
    required this.all,
    required this.recent,
    required this.followUp,
  });

  factory PatientsCountsModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientsCountsModel(
      all: _parseInt(json['all']),
      recent: _parseInt(json['recent']),
      followUp: _parseInt(json['follow_up']),
    );
  }
}

class PatientSummaryApiModel {
  final int? id;
  final String patientCode;
  final String fullName;
  final int age;
  final String gender;
  final String country;
  final String visitLabel;
  final String lastVisitAt;

  const PatientSummaryApiModel({
    this.id,
    required this.patientCode,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.country,
    required this.visitLabel,
    required this.lastVisitAt,
  });

  factory PatientSummaryApiModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientSummaryApiModel(
      id: _parseNullableInt(json['id']),
      patientCode: json['patient_code']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      age: _parseInt(json['age']),
      gender: json['gender']?.toString() ?? '',
      country: json['country']?.toString() ?? 'IN',
      visitLabel: json['visit_label']?.toString() ?? '',
      lastVisitAt: json['last_visit_at']?.toString() ?? '',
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
