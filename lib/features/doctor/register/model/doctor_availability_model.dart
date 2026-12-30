class DoctorAvailabilityRequestModel {
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final int bufferMinutes;
  final List<String> consultationModes;
  final String timezone;

  const DoctorAvailabilityRequestModel({
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.bufferMinutes,
    required this.consultationModes,
    this.timezone = 'Asia/Kolkata',
  });

  Map<String, dynamic> toJson() => {
        'working_days': workingDays,
        'start_time': startTime,
        'end_time': endTime,
        'slot_duration_minutes': slotDurationMinutes,
        'buffer_minutes': bufferMinutes,
        'consultation_modes': consultationModes,
        'timezone': timezone,
      };
}

class DoctorAvailabilityResponseModel {
  final String message;
  final int? id;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int? slotDurationMinutes;
  final int? bufferMinutes;
  final List<String> consultationModes;
  final String timezone;

  const DoctorAvailabilityResponseModel({
    required this.message,
    this.id,
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    this.slotDurationMinutes,
    this.bufferMinutes,
    required this.consultationModes,
    required this.timezone,
  });

  factory DoctorAvailabilityResponseModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return DoctorAvailabilityResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      workingDays: parseList(json['working_days']),
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      slotDurationMinutes: json['slot_duration_minutes'] is int
          ? json['slot_duration_minutes'] as int
          : int.tryParse(json['slot_duration_minutes']?.toString() ?? ''),
      bufferMinutes: json['buffer_minutes'] is int
          ? json['buffer_minutes'] as int
          : int.tryParse(json['buffer_minutes']?.toString() ?? ''),
      consultationModes: parseList(json['consultation_modes']),
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
    );
  }
}
