class YogaProfileStep2OptionsModel {
  final List<String> primaryQualifications;
  final List<String> additionalQualifications;
  final List<String> specialisations;
  final List<String> teachingTypes;

  const YogaProfileStep2OptionsModel({
    this.primaryQualifications = const [],
    this.additionalQualifications = const [],
    this.specialisations = const [],
    this.teachingTypes = const [],
  });

  factory YogaProfileStep2OptionsModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return YogaProfileStep2OptionsModel(
      primaryQualifications: parseList(json['primary_qualifications']),
      additionalQualifications: parseList(json['additional_qualifications']),
      specialisations: parseList(json['specialisations']),
      teachingTypes: parseList(json['teaching_types']),
    );
  }
}
