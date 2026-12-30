class HomeDashboardModel {
  final HomeDoctorModel? doctor;
  final HomeTodaySummaryModel? todaySummary;
  final HomeNextConsultationModel? nextConsultation;
  final int newAppointmentsCount;
  final List<HomeUpcomingTodayModel> upcomingToday;
  final HomeFollowUpQueueModel? followUpQueue;
  final HomeAvailabilityModel? availability;

  const HomeDashboardModel({
    this.doctor,
    this.todaySummary,
    this.nextConsultation,
    required this.newAppointmentsCount,
    required this.upcomingToday,
    this.followUpQueue,
    this.availability,
  });

  factory HomeDashboardModel.fromJson(Map<dynamic, dynamic> json) {
    final rawUpcoming = json['upcoming_today'];
    final upcomingList = rawUpcoming is List
        ? rawUpcoming
            .whereType<Map>()
            .map((e) => HomeUpcomingTodayModel.fromJson(e))
            .toList()
        : <HomeUpcomingTodayModel>[];

    return HomeDashboardModel(
      doctor: json['doctor'] is Map
          ? HomeDoctorModel.fromJson(json['doctor'] as Map)
          : null,
      todaySummary: json['today_summary'] is Map
          ? HomeTodaySummaryModel.fromJson(json['today_summary'] as Map)
          : null,
      nextConsultation: json['next_consultation'] is Map
          ? HomeNextConsultationModel.fromJson(json['next_consultation'] as Map)
          : null,
      newAppointmentsCount: _parseInt(json['new_appointments_count']),
      upcomingToday: upcomingList,
      followUpQueue: json['follow_up_queue'] is Map
          ? HomeFollowUpQueueModel.fromJson(json['follow_up_queue'] as Map)
          : null,
      availability: json['availability'] is Map
          ? HomeAvailabilityModel.fromJson(json['availability'] as Map)
          : null,
    );
  }
}

class HomeDoctorModel {
  final int? id;
  final String fullName;
  final String? profilePhotoUrl;
  final String timezone;
  final bool acceptingInstantCalls;
  final int unreadNotificationsCount;

  const HomeDoctorModel({
    this.id,
    required this.fullName,
    this.profilePhotoUrl,
    required this.timezone,
    required this.acceptingInstantCalls,
    required this.unreadNotificationsCount,
  });

  factory HomeDoctorModel.fromJson(Map<dynamic, dynamic> json) {
    return HomeDoctorModel(
      id: _parseNullableInt(json['id']),
      fullName: json['full_name']?.toString() ?? '',
      profilePhotoUrl: json['profile_photo_url']?.toString(),
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
      acceptingInstantCalls: json['accepting_instant_calls'] == true,
      unreadNotificationsCount: _parseInt(json['unread_notifications_count']),
    );
  }
}

class HomeTodaySummaryModel {
  final String date;
  final int bookedCount;
  final int upcomingCount;
  final int completedCount;

  const HomeTodaySummaryModel({
    required this.date,
    required this.bookedCount,
    required this.upcomingCount,
    required this.completedCount,
  });

  factory HomeTodaySummaryModel.fromJson(Map<dynamic, dynamic> json) {
    return HomeTodaySummaryModel(
      date: json['date']?.toString() ?? '',
      bookedCount: _parseInt(json['booked_count']),
      upcomingCount: _parseInt(json['upcoming_count']),
      completedCount: _parseInt(json['completed_count']),
    );
  }
}

class HomePatientSummaryModel {
  final int? id;
  final String patientCode;
  final String fullName;
  final int age;
  final String gender;
  final String country;

  const HomePatientSummaryModel({
    this.id,
    required this.patientCode,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.country,
  });

  factory HomePatientSummaryModel.fromJson(Map<dynamic, dynamic> json) {
    return HomePatientSummaryModel(
      id: _parseNullableInt(json['id']),
      patientCode: json['patient_code']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      age: _parseInt(json['age']),
      gender: json['gender']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
    );
  }
}

class HomeNextConsultationModel {
  final int? id;
  final String bookingCode;
  final HomePatientSummaryModel? patient;
  final String mode;
  final String visitType;
  final String startAtUtc;
  final String endAtUtc;

  const HomeNextConsultationModel({
    this.id,
    required this.bookingCode,
    this.patient,
    required this.mode,
    required this.visitType,
    required this.startAtUtc,
    required this.endAtUtc,
  });

  factory HomeNextConsultationModel.fromJson(Map<dynamic, dynamic> json) {
    return HomeNextConsultationModel(
      id: _parseNullableInt(json['id']),
      bookingCode: json['booking_code']?.toString() ?? '',
      patient: json['patient'] is Map
          ? HomePatientSummaryModel.fromJson(json['patient'] as Map)
          : null,
      mode: json['mode']?.toString() ?? 'VIDEO',
      visitType: json['visit_type']?.toString() ?? 'FOLLOW_UP',
      startAtUtc: json['start_at_utc']?.toString() ?? '',
      endAtUtc: json['end_at_utc']?.toString() ?? '',
    );
  }
}

class HomeUpcomingTodayModel {
  final int? id;
  final String bookingCode;
  final int? patientId;
  final String patientName;
  final String mode;
  final String visitType;
  final String country;
  final bool isInternational;
  final String startAtUtc;

  const HomeUpcomingTodayModel({
    this.id,
    required this.bookingCode,
    this.patientId,
    required this.patientName,
    required this.mode,
    required this.visitType,
    required this.country,
    required this.isInternational,
    required this.startAtUtc,
  });

  factory HomeUpcomingTodayModel.fromJson(Map<dynamic, dynamic> json) {
    return HomeUpcomingTodayModel(
      id: _parseNullableInt(json['id']),
      bookingCode: json['booking_code']?.toString() ?? '',
      patientId: _parseNullableInt(json['patient_id']),
      patientName: json['patient_name']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'VIDEO',
      visitType: json['visit_type']?.toString() ?? 'INITIAL',
      country: json['country']?.toString() ?? '',
      isInternational: json['is_international'] == true,
      startAtUtc: json['start_at_utc']?.toString() ?? '',
    );
  }
}

class HomeFollowUpQueueModel {
  final int totalThisWeek;
  final int bookedCount;
  final int awaitingBookingCount;

  const HomeFollowUpQueueModel({
    required this.totalThisWeek,
    required this.bookedCount,
    required this.awaitingBookingCount,
  });

  factory HomeFollowUpQueueModel.fromJson(Map<dynamic, dynamic> json) {
    return HomeFollowUpQueueModel(
      totalThisWeek: _parseInt(json['total_this_week']),
      bookedCount: _parseInt(json['booked_count']),
      awaitingBookingCount: _parseInt(json['awaiting_booking_count']),
    );
  }
}

class HomeAvailabilityModel {
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
  final List<String> consultationModes;
  final String timezone;

  const HomeAvailabilityModel({
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.consultationModes,
    required this.timezone,
  });

  factory HomeAvailabilityModel.fromJson(Map<dynamic, dynamic> json) {
    final rawModes = json['consultation_modes'];
    final modes = rawModes is List
        ? rawModes.map((e) => e.toString()).toList()
        : <String>[];

    return HomeAvailabilityModel(
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      slotDurationMinutes: _parseInt(json['slot_duration_minutes']),
      consultationModes: modes,
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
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
