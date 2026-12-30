class YogaProfileStep4RequestModel {
  final String phoneNumber;
  final String country;
  final List<String> sessionCategories;
  final List<String> learnerLevels;
  final List<String> classFormats;
  final String countryOfTeaching;
  final String timezone;

  const YogaProfileStep4RequestModel({
    required this.phoneNumber,
    this.country = 'IN',
    required this.sessionCategories,
    required this.learnerLevels,
    required this.classFormats,
    required this.countryOfTeaching,
    required this.timezone,
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'country': country,
        'session_categories': sessionCategories,
        'learner_levels': learnerLevels,
        'class_formats': classFormats,
        'country_of_teaching': countryOfTeaching,
        'timezone': timezone,
      };
}

class YogaProfileStep4ResponseModel {
  final String message;
  final int? id;
  final List<String> sessionCategories;
  final List<String> learnerLevels;
  final List<String> classFormats;
  final String countryOfTeaching;
  final String timezone;
  final String? verificationStatus;
  final bool isApproved;
  final String? nextStep;

  const YogaProfileStep4ResponseModel({
    required this.message,
    this.id,
    this.sessionCategories = const [],
    this.learnerLevels = const [],
    this.classFormats = const [],
    this.countryOfTeaching = '',
    this.timezone = '',
    this.verificationStatus,
    this.isApproved = false,
    this.nextStep,
  });

  factory YogaProfileStep4ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return YogaProfileStep4ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      sessionCategories: parseList(json['session_categories']),
      learnerLevels: parseList(json['learner_levels']),
      classFormats: parseList(json['class_formats']),
      countryOfTeaching: json['country_of_teaching']?.toString() ?? '',
      timezone: json['timezone']?.toString() ?? '',
      verificationStatus: json['verification_status']?.toString(),
      isApproved: json['is_approved'] == true,
      nextStep: json['next_step']?.toString(),
    );
  }
}
