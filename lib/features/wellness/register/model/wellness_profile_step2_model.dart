class WellnessProfileStep2RequestModel {
  final String phoneNumber;
  final String country;
  final List<String> focusAreas;
  final String coachingQualification;
  final int yearsOfExperience;
  final String practiceType;
  final String organisationName;
  final List<String> sessionFormats;
  final String biography;

  const WellnessProfileStep2RequestModel({
    required this.phoneNumber,
    this.country = 'IN',
    required this.focusAreas,
    required this.coachingQualification,
    required this.yearsOfExperience,
    required this.practiceType,
    required this.organisationName,
    required this.sessionFormats,
    required this.biography,
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'country': country,
        'focus_areas': focusAreas,
        'coaching_qualification': coachingQualification,
        'years_of_experience': yearsOfExperience,
        'practice_type': practiceType,
        'organisation_name': organisationName,
        'session_formats': sessionFormats,
        'biography': biography,
      };
}

class WellnessProfileStep2ResponseModel {
  final String message;
  final int? id;
  final List<String> focusAreas;
  final String coachingQualification;
  final int yearsOfExperience;
  final String practiceType;
  final String organisationName;
  final List<String> sessionFormats;
  final String biography;
  final String? nextStep;

  const WellnessProfileStep2ResponseModel({
    required this.message,
    this.id,
    required this.focusAreas,
    required this.coachingQualification,
    required this.yearsOfExperience,
    required this.practiceType,
    required this.organisationName,
    required this.sessionFormats,
    required this.biography,
    this.nextStep,
  });

  factory WellnessProfileStep2ResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    List<String> parseList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return WellnessProfileStep2ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      focusAreas: parseList(json['focus_areas']),
      coachingQualification: json['coaching_qualification']?.toString() ?? '',
      yearsOfExperience: json['years_of_experience'] is int
          ? json['years_of_experience'] as int
          : int.tryParse(json['years_of_experience']?.toString() ?? '') ?? 0,
      practiceType: json['practice_type']?.toString() ?? '',
      organisationName: json['organisation_name']?.toString() ?? '',
      sessionFormats: parseList(json['session_formats']),
      biography: json['biography']?.toString() ?? '',
      nextStep: json['next_step']?.toString(),
    );
  }
}
