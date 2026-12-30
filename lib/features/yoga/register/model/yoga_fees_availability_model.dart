class YogaFeesRequestModel {
  final String phoneNumber;
  final int groupFeeInr;
  final int individualFeeInr;
  final int groupFeeUsd;
  final int individualFeeUsd;

  const YogaFeesRequestModel({
    required this.phoneNumber,
    required this.groupFeeInr,
    required this.individualFeeInr,
    this.groupFeeUsd = 0,
    this.individualFeeUsd = 0,
  });

  Map<String, dynamic> toJson() => {
        if (phoneNumber.isNotEmpty) 'phone_number': phoneNumber,
        'group_fee_inr': groupFeeInr,
        'individual_fee_inr': individualFeeInr,
        'group_fee_usd': groupFeeUsd,
        'individual_fee_usd': individualFeeUsd,
      };
}

class YogaFeesResponseModel {
  final String message;
  final int? id;
  final int? groupFeeInr;
  final int? individualFeeInr;
  final int? groupFeeUsd;
  final int? individualFeeUsd;
  final String currency;

  const YogaFeesResponseModel({
    required this.message,
    this.id,
    this.groupFeeInr,
    this.individualFeeInr,
    this.groupFeeUsd,
    this.individualFeeUsd,
    this.currency = 'INR',
  });

  factory YogaFeesResponseModel.fromJson(Map<dynamic, dynamic> json) {
    int? parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '');

    return YogaFeesResponseModel(
      message: json['message']?.toString() ?? '',
      id: parseInt(json['id']),
      groupFeeInr: parseInt(json['group_fee_inr']),
      individualFeeInr: parseInt(json['individual_fee_inr']),
      groupFeeUsd: parseInt(json['group_fee_usd']),
      individualFeeUsd: parseInt(json['individual_fee_usd']),
      currency: json['currency']?.toString() ?? 'INR',
    );
  }
}

class YogaAvailabilityRequestModel {
  final String phoneNumber;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final int bufferMinutes;
  final String timezone;

  const YogaAvailabilityRequestModel({
    required this.phoneNumber,
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.bufferMinutes,
    required this.timezone,
  });

  Map<String, dynamic> toJson() => {
        if (phoneNumber.isNotEmpty) 'phone_number': phoneNumber,
        'working_days': workingDays,
        'start_time': startTime,
        'end_time': endTime,
        'slot_duration_minutes': slotDurationMinutes,
        'buffer_minutes': bufferMinutes,
        'timezone': timezone,
      };
}

class YogaAvailabilityResponseModel {
  final String message;
  final int? id;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final int bufferMinutes;
  final String timezone;

  const YogaAvailabilityResponseModel({
    required this.message,
    this.id,
    this.workingDays = const [],
    this.startTime = '',
    this.endTime = '',
    this.slotDurationMinutes = 45,
    this.bufferMinutes = 15,
    this.timezone = 'IST (UTC+05:30)',
  });

  factory YogaAvailabilityResponseModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v, int fallback) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? fallback;

    final rawDays = json['working_days'];
    final days = rawDays is List
        ? rawDays.map((e) => e.toString()).toList()
        : <String>[];

    return YogaAvailabilityResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      workingDays: days,
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      slotDurationMinutes: parseInt(json['slot_duration_minutes'], 45),
      bufferMinutes: parseInt(json['buffer_minutes'], 15),
      timezone: json['timezone']?.toString() ?? 'IST (UTC+05:30)',
    );
  }
}
