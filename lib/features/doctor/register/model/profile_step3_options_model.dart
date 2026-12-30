class ProfileStep3OptionsModel {
  final List<String> registrationCouncils;

  const ProfileStep3OptionsModel({
    required this.registrationCouncils,
  });

  factory ProfileStep3OptionsModel.fromJson(Map<dynamic, dynamic> json) {
    final raw = json['registration_councils'];
    final councils =
        raw is List ? raw.map((e) => e.toString()).toList() : <String>[];
    return ProfileStep3OptionsModel(registrationCouncils: councils);
  }
}
