class ScheduleResponseModel {
  final String date;
  final String tab;
  final String timezone;
  final ScheduleCountsModel counts;
  final Map<String, ScheduleCalendarDotModel> calendarDots;
  final List<ScheduleAppointmentModel> appointments;

  const ScheduleResponseModel({
    required this.date,
    required this.tab,
    required this.timezone,
    required this.counts,
    required this.calendarDots,
    required this.appointments,
  });

  factory ScheduleResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawDots = json['calendar_dots'];
    final dotsMap = <String, ScheduleCalendarDotModel>{};
    if (rawDots is Map) {
      rawDots.forEach((key, value) {
        if (value is Map) {
          dotsMap[key.toString()] = ScheduleCalendarDotModel.fromJson(value);
        }
      });
    }

    final rawAppointments = json['appointments'];
    final appointmentList = rawAppointments is List
        ? rawAppointments
            .whereType<Map>()
            .map((e) => ScheduleAppointmentModel.fromJson(e))
            .toList()
        : <ScheduleAppointmentModel>[];

    return ScheduleResponseModel(
      date: json['date']?.toString() ?? '',
      tab: json['tab']?.toString() ?? 'upcoming',
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
      counts: json['counts'] is Map
          ? ScheduleCountsModel.fromJson(json['counts'] as Map)
          : const ScheduleCountsModel(upcoming: 0, newCount: 0, completed: 0),
      calendarDots: dotsMap,
      appointments: appointmentList,
    );
  }
}

class ScheduleCountsModel {
  final int upcoming;
  final int newCount;
  final int completed;

  const ScheduleCountsModel({
    required this.upcoming,
    required this.newCount,
    required this.completed,
  });

  factory ScheduleCountsModel.fromJson(Map<dynamic, dynamic> json) {
    return ScheduleCountsModel(
      upcoming: _parseInt(json['upcoming']),
      newCount: _parseInt(json['new']),
      completed: _parseInt(json['completed']),
    );
  }
}

class ScheduleCalendarDotModel {
  final bool hasBooked;
  final bool hasNewBooking;

  const ScheduleCalendarDotModel({
    required this.hasBooked,
    required this.hasNewBooking,
  });

  factory ScheduleCalendarDotModel.fromJson(Map<dynamic, dynamic> json) {
    return ScheduleCalendarDotModel(
      hasBooked: json['has_booked'] == true,
      hasNewBooking: json['has_new_booking'] == true,
    );
  }
}

class ScheduleAppointmentModel {
  final int? id;
  final String bookingCode;
  final int? patientId;
  final String patientName;
  final String mode;
  final String visitType;
  final String status;
  final bool isNewBooking;
  final bool isUpNext;
  final bool isInternational;
  final String country;
  final String startAtUtc;
  final String endAtUtc;

  const ScheduleAppointmentModel({
    this.id,
    required this.bookingCode,
    this.patientId,
    required this.patientName,
    required this.mode,
    required this.visitType,
    required this.status,
    required this.isNewBooking,
    required this.isUpNext,
    required this.isInternational,
    required this.country,
    required this.startAtUtc,
    required this.endAtUtc,
  });

  factory ScheduleAppointmentModel.fromJson(Map<dynamic, dynamic> json) {
    return ScheduleAppointmentModel(
      id: _parseNullableInt(json['id']),
      bookingCode: json['booking_code']?.toString() ?? '',
      patientId: _parseNullableInt(json['patient_id']),
      patientName: json['patient_name']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'VIDEO',
      visitType: json['visit_type']?.toString() ?? 'INITIAL',
      status: json['status']?.toString() ?? 'CONFIRMED',
      isNewBooking: json['is_new_booking'] == true,
      isUpNext: json['is_up_next'] == true,
      isInternational: json['is_international'] == true,
      country: json['country']?.toString() ?? 'IN',
      startAtUtc: json['start_at_utc']?.toString() ?? '',
      endAtUtc: json['end_at_utc']?.toString() ?? '',
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _parseNullableInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
}
