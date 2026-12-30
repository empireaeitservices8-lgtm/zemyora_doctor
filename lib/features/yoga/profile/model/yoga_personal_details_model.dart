class YogaPersonalDetailsModel {
  final String? message;
  final int id;
  final String fullName;
  final String phoneNumber;
  final bool isPhoneVerified;
  final String gender;
  final String country;
  final String state;
  final String city;
  final String email;
  final List<String> languagesSpoken;
  final String? profilePhotoUrl;
  final String nextStep;

  const YogaPersonalDetailsModel({
    this.message,
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.isPhoneVerified,
    required this.gender,
    required this.country,
    required this.state,
    required this.city,
    required this.email,
    required this.languagesSpoken,
    this.profilePhotoUrl,
    required this.nextStep,
  });

  factory YogaPersonalDetailsModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawLangs = map['languages_spoken'];
    final photo = map['profile_photo_url']?.toString().trim();
    final msg = map['message']?.toString().trim();

    return YogaPersonalDetailsModel(
      message: msg != null && msg.isNotEmpty ? msg : null,
      id: _asInt(map['id']),
      fullName: map['full_name']?.toString().trim() ?? '',
      phoneNumber: map['phone_number']?.toString().trim() ?? '',
      isPhoneVerified: map['is_phone_verified'] == true,
      gender: map['gender']?.toString().trim() ?? '',
      country: map['country']?.toString().trim() ?? '',
      state: map['state']?.toString().trim() ?? '',
      city: map['city']?.toString().trim() ?? '',
      email: map['email']?.toString().trim() ?? '',
      languagesSpoken: rawLangs is List
          ? rawLangs
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
          : const [],
      profilePhotoUrl: photo != null && photo.isNotEmpty ? photo : null,
      nextStep: map['next_step']?.toString().trim() ?? '',
    );
  }

  String get locationSummary => [
        if (city.isNotEmpty) city,
        if (state.isNotEmpty) state,
      ].join(', ');
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
