class ConsultationSettingsModel {
  final int? id;
  final String message;
  final int videoFee;
  final int audioFee;
  final String currency;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final bool acceptingInstantCalls;
  final List<String> consultationModes;
  final String timezone;

  const ConsultationSettingsModel({
    this.id,
    this.message = '',
    required this.videoFee,
    required this.audioFee,
    this.currency = 'INR',
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    required this.acceptingInstantCalls,
    required this.consultationModes,
    this.timezone = 'Asia/Kolkata',
  });

  Map<String, dynamic> toJson() => {
        'video_fee': videoFee,
        'audio_fee': audioFee,
        'currency': currency,
        'working_days': workingDays,
        'start_time': startTime,
        'end_time': endTime,
        'accepting_instant_calls': acceptingInstantCalls,
        'consultation_modes': consultationModes,
        'timezone': timezone,
      };

  factory ConsultationSettingsModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    int parseInt(dynamic value) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    return ConsultationSettingsModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      message: json['message']?.toString() ?? '',
      videoFee: parseInt(json['video_fee']),
      audioFee: parseInt(json['audio_fee']),
      currency: json['currency']?.toString() ?? 'INR',
      workingDays: parseList(json['working_days']),
      startTime: json['start_time']?.toString() ?? '09:00 AM',
      endTime: json['end_time']?.toString() ?? '05:00 PM',
      acceptingInstantCalls: json['accepting_instant_calls'] == true,
      consultationModes: parseList(json['consultation_modes']),
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
    );
  }
}
