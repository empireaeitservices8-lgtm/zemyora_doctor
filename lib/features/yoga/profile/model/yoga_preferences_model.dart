class YogaPreferencesModel {
  final String? message;
  final int id;
  final String language;
  final String languageLabel;
  final bool classReminders;
  final bool newBookings;
  final bool libraryUpdates;

  const YogaPreferencesModel({
    this.message,
    required this.id,
    required this.language,
    required this.languageLabel,
    required this.classReminders,
    required this.newBookings,
    required this.libraryUpdates,
  });

  factory YogaPreferencesModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final msg = map['message']?.toString().trim();
    final lang = map['language']?.toString().trim() ?? '';
    final langLabel = map['language_label']?.toString().trim() ?? '';

    return YogaPreferencesModel(
      message: msg != null && msg.isNotEmpty ? msg : null,
      id: _asInt(map['id']),
      language: lang,
      languageLabel: langLabel.isNotEmpty ? langLabel : _labelForCode(lang),
      classReminders: map['class_reminders'] == true,
      newBookings: map['new_bookings'] == true,
      libraryUpdates: map['library_updates'] == true,
    );
  }
}

String _labelForCode(String code) {
  switch (code.toLowerCase()) {
    case 'ml':
      return 'Malayalam';
    case 'hi':
      return 'Hindi';
    case 'ta':
      return 'Tamil';
    case 'en':
    default:
      return code.isNotEmpty && code.length > 2 ? code : 'English';
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
