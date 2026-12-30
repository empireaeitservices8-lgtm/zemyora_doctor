class ProfileStep4OptionsModel {
  final List<String> countriesOfPractice;
  final List<String> additionalJurisdictions;

  const ProfileStep4OptionsModel({
    required this.countriesOfPractice,
    required this.additionalJurisdictions,
  });

  factory ProfileStep4OptionsModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return ProfileStep4OptionsModel(
      countriesOfPractice: parseList(json['countries_of_practice']),
      additionalJurisdictions: parseList(json['additional_jurisdictions']),
    );
  }
}
