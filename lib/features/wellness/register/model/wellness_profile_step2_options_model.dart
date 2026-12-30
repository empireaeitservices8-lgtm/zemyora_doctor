class WellnessProfileStep2OptionsModel {
  final List<String> focusAreas;
  final List<String> coachingQualifications;
  final List<String> practiceTypes;
  final List<String> sessionFormats;

  const WellnessProfileStep2OptionsModel({
    required this.focusAreas,
    required this.coachingQualifications,
    required this.practiceTypes,
    required this.sessionFormats,
  });

  factory WellnessProfileStep2OptionsModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    List<String> parseList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return WellnessProfileStep2OptionsModel(
      focusAreas: parseList(json['focus_areas']),
      coachingQualifications: parseList(json['coaching_qualifications']),
      practiceTypes: parseList(json['practice_types']),
      sessionFormats: parseList(json['session_formats']),
    );
  }
}
