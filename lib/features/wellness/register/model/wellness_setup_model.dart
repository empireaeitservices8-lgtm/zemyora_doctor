class WellnessSetupRequestModel {
  final String? phoneNumber;
  final num individualFeeInr;
  final num groupFeeInr;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final String timezone;

  const WellnessSetupRequestModel({
    this.phoneNumber,
    required this.individualFeeInr,
    required this.groupFeeInr,
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.timezone,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'individual_fee_inr': individualFeeInr,
      'group_fee_inr': groupFeeInr,
      'working_days': workingDays,
      'start_time': startTime,
      'end_time': endTime,
      'slot_duration_minutes': slotDurationMinutes,
      'timezone': timezone,
    };
    if (phoneNumber != null && phoneNumber!.trim().isNotEmpty) {
      map['phone_number'] = phoneNumber!.trim();
    }
    return map;
  }
}

class WellnessSetupResponseModel {
  final String message;
  final int? id;
  final num individualFeeInr;
  final num groupFeeInr;
  final String currency;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final String timezone;

  const WellnessSetupResponseModel({
    required this.message,
    this.id,
    required this.individualFeeInr,
    required this.groupFeeInr,
    required this.currency,
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.timezone,
  });

  factory WellnessSetupResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawDays = json['working_days'];
    final days = rawDays is List
        ? rawDays.map((e) => e.toString()).toList()
        : <String>[];

    num parseNum(dynamic value) {
      if (value is num) return value;
      return num.tryParse(value?.toString() ?? '') ?? 0;
    }

    return WellnessSetupResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      individualFeeInr: parseNum(json['individual_fee_inr']),
      groupFeeInr: parseNum(json['group_fee_inr']),
      currency: json['currency']?.toString() ?? 'INR',
      workingDays: days,
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      slotDurationMinutes: json['slot_duration_minutes'] is int
          ? json['slot_duration_minutes'] as int
          : int.tryParse(json['slot_duration_minutes']?.toString() ?? '') ?? 30,
      timezone: json['timezone']?.toString() ?? '',
    );
  }
}
