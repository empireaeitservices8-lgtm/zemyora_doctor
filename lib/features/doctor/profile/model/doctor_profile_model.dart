class DoctorProfileModel {
  final int? id;
  final String fullName;
  final String phoneNumber;
  final bool isPhoneVerified;
  final String email;
  final String location;
  final List<String> languagesSpoken;
  final String? profilePhotoUrl;
  final String qualifications;
  final String specialization;
  final String registrationNumber;
  final String registeringCouncil;
  final int experienceYears;
  final int consultationFee;
  final String verificationStatus;

  const DoctorProfileModel({
    this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.isPhoneVerified,
    required this.email,
    required this.location,
    required this.languagesSpoken,
    this.profilePhotoUrl,
    required this.qualifications,
    required this.specialization,
    required this.registrationNumber,
    required this.registeringCouncil,
    required this.experienceYears,
    required this.consultationFee,
    required this.verificationStatus,
  });

  factory DoctorProfileModel.fromJson(Map<dynamic, dynamic> json) {
    final rawLangs = json['languages_spoken'];
    final langs = rawLangs is List
        ? rawLangs.map((e) => e.toString()).toList()
        : <String>[];

    int parseInt(dynamic value) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    return DoctorProfileModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      fullName: json['full_name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      isPhoneVerified: json['is_phone_verified'] == true,
      email: json['email']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      languagesSpoken: langs,
      profilePhotoUrl: json['profile_photo_url']?.toString(),
      qualifications: json['qualifications']?.toString() ?? '',
      specialization: json['specialization']?.toString() ?? '',
      registrationNumber: json['registration_number']?.toString() ?? '',
      registeringCouncil: json['registering_council']?.toString() ?? '',
      experienceYears: parseInt(json['experience_years']),
      consultationFee: parseInt(json['consultation_fee']),
      verificationStatus: json['verification_status']?.toString() ?? '',
    );
  }
}
