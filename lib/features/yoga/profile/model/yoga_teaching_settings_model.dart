class YogaTeachingSettingsModel {
  final String? message;
  final int id;
  final num groupFeeInr;
  final num individualFeeInr;
  final num groupFeeUsd;
  final num individualFeeUsd;
  final String currency;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final int bufferMinutes;
  final String timezone;

  const YogaTeachingSettingsModel({
    this.message,
    required this.id,
    required this.groupFeeInr,
    required this.individualFeeInr,
    required this.groupFeeUsd,
    required this.individualFeeUsd,
    required this.currency,
    required this.workingDays,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.bufferMinutes,
    required this.timezone,
  });

  factory YogaTeachingSettingsModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final msg = map['message']?.toString().trim();
    final rawDays = map['working_days'];

    return YogaTeachingSettingsModel(
      message: msg != null && msg.isNotEmpty ? msg : null,
      id: _asInt(map['id']),
      groupFeeInr: _asNum(map['group_fee_inr']),
      individualFeeInr: _asNum(map['individual_fee_inr']),
      groupFeeUsd: _asNum(map['group_fee_usd']),
      individualFeeUsd: _asNum(map['individual_fee_usd']),
      currency: map['currency']?.toString().trim().isNotEmpty == true
          ? map['currency'].toString().trim()
          : 'INR',
      workingDays: rawDays is List
          ? rawDays
              .map((e) => e.toString().trim().toUpperCase())
              .where((e) => e.isNotEmpty)
              .toList()
          : const [],
      startTime: map['start_time']?.toString().trim() ?? '',
      endTime: map['end_time']?.toString().trim() ?? '',
      slotDurationMinutes: _asInt(map['slot_duration_minutes']),
      bufferMinutes: _asInt(map['buffer_minutes']),
      timezone: map['timezone']?.toString().trim() ?? '',
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

num _asNum(dynamic value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}
