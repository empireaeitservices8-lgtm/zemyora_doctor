class ProfileStep2RequestModel {
  final String phoneNumber;
  final String primaryQualification;
  final String additionalQualifications;
  final String specialisation;
  final int yearsOfExperience;
  final String practiceType;
  final String clinicName;
  final String biography;

  const ProfileStep2RequestModel({
    required this.phoneNumber,
    required this.primaryQualification,
    required this.additionalQualifications,
    required this.specialisation,
    required this.yearsOfExperience,
    required this.practiceType,
    required this.clinicName,
    required this.biography,
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'primary_qualification': primaryQualification,
        'additional_qualifications': additionalQualifications,
        'specialisation': specialisation,
        'years_of_experience': yearsOfExperience,
        'practice_type': practiceType,
        'clinic_name': clinicName,
        'biography': biography,
      };
}

class ProfileStep2ResponseModel {
  final String message;
  final int? id;
  final String primaryQualification;
  final String additionalQualifications;
  final String specialisation;
  final int? yearsOfExperience;
  final String practiceType;
  final String clinicName;
  final String biography;

  const ProfileStep2ResponseModel({
    required this.message,
    this.id,
    required this.primaryQualification,
    required this.additionalQualifications,
    required this.specialisation,
    this.yearsOfExperience,
    required this.practiceType,
    required this.clinicName,
    required this.biography,
  });

  factory ProfileStep2ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return ProfileStep2ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      primaryQualification: json['primary_qualification']?.toString() ?? '',
      additionalQualifications:
          json['additional_qualifications']?.toString() ?? '',
      specialisation: json['specialisation']?.toString() ?? '',
      yearsOfExperience: json['years_of_experience'] is int
          ? json['years_of_experience'] as int
          : int.tryParse(json['years_of_experience']?.toString() ?? ''),
      practiceType: json['practice_type']?.toString() ?? '',
      clinicName: json['clinic_name']?.toString() ?? '',
      biography: json['biography']?.toString() ?? '',
    );
  }
}
