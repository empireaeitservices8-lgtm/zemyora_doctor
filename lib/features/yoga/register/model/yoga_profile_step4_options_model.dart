class YogaProfileStep4OptionsModel {
  final List<String> sessionCategories;
  final List<String> learnerLevels;
  final List<String> classFormats;
  final List<String> countries;
  final List<String> timezones;

  const YogaProfileStep4OptionsModel({
    this.sessionCategories = const [],
    this.learnerLevels = const [],
    this.classFormats = const [],
    this.countries = const [],
    this.timezones = const [],
  });

  factory YogaProfileStep4OptionsModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return YogaProfileStep4OptionsModel(
      sessionCategories: parseList(json['session_categories']),
      learnerLevels: parseList(json['learner_levels']),
      classFormats: parseList(json['class_formats']),
      countries: parseList(json['countries']),
      timezones: parseList(json['timezones']),
    );
  }
}
