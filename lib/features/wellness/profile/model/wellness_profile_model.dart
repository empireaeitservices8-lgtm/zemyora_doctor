class WellnessProfileModel {
  final String? message;
  final int id;
  final String fullName;
  final String phoneNumber;
  final bool isPhoneVerified;
  final String email;
  final String gender;
  final String country;
  final String state;
  final String city;
  final List<String> languagesSpoken;
  final int yearsOfExperience;
  final String roleLabel;
  final String? profilePhotoUrl;

  const WellnessProfileModel({
    this.message,
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.isPhoneVerified,
    required this.email,
    required this.gender,
    required this.country,
    required this.state,
    required this.city,
    required this.languagesSpoken,
    required this.yearsOfExperience,
    required this.roleLabel,
    this.profilePhotoUrl,
  });

  factory WellnessProfileModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final rawLangs = json['languages_spoken'];
    final langs = rawLangs is List
        ? rawLangs.map((e) => e.toString()).toList()
        : <String>[];

    final photo = json['profile_photo_url']?.toString();

    return WellnessProfileModel(
      message: json['message']?.toString(),
      id: parseInt(json['id']),
      fullName: json['full_name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      isPhoneVerified: json['is_phone_verified'] == true,
      email: json['email']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      languagesSpoken: langs,
      yearsOfExperience: parseInt(json['years_of_experience']),
      roleLabel: json['role_label']?.toString() ?? 'Wellness coach',
      profilePhotoUrl: (photo != null && photo.isNotEmpty) ? photo : null,
    );
  }
}
