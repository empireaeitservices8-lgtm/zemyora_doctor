class YogaProfileStep2RequestModel {
  final String phoneNumber;
  final String country;
  final String primaryQualification;
  final String additionalQualifications;
  final List<String> specialisations;
  final int yearsOfExperience;
  final String teachingType;
  final String studioName;
  final String biography;

  const YogaProfileStep2RequestModel({
    required this.phoneNumber,
    this.country = 'IN',
    required this.primaryQualification,
    required this.additionalQualifications,
    required this.specialisations,
    required this.yearsOfExperience,
    required this.teachingType,
    required this.studioName,
    required this.biography,
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'country': country,
        'primary_qualification': primaryQualification,
        'additional_qualifications': additionalQualifications,
        'specialisations': specialisations,
        'years_of_experience': yearsOfExperience,
        'teaching_type': teachingType,
        'studio_name': studioName,
        'biography': biography,
      };
}

class YogaProfileStep2ResponseModel {
  final String message;
  final int? id;
  final String primaryQualification;
  final String additionalQualifications;
  final List<String> specialisations;
  final int yearsOfExperience;
  final String teachingType;
  final String studioName;
  final String biography;
  final String? nextStep;

  const YogaProfileStep2ResponseModel({
    required this.message,
    this.id,
    this.primaryQualification = '',
    this.additionalQualifications = '',
    this.specialisations = const [],
    this.yearsOfExperience = 0,
    this.teachingType = '',
    this.studioName = '',
    this.biography = '',
    this.nextStep,
  });

  factory YogaProfileStep2ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawSpecs = json['specialisations'];
    final specs = rawSpecs is List
        ? rawSpecs.map((e) => e.toString()).toList()
        : <String>[];

    return YogaProfileStep2ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      primaryQualification: json['primary_qualification']?.toString() ?? '',
      additionalQualifications:
          json['additional_qualifications']?.toString() ?? '',
      specialisations: specs,
      yearsOfExperience: json['years_of_experience'] is int
          ? json['years_of_experience'] as int
          : int.tryParse(json['years_of_experience']?.toString() ?? '') ?? 0,
      teachingType: json['teaching_type']?.toString() ?? '',
      studioName: json['studio_name']?.toString() ?? '',
      biography: json['biography']?.toString() ?? '',
      nextStep: json['next_step']?.toString(),
    );
  }
}
