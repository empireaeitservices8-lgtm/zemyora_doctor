class WellnessThisWeekCheckinsModel {
  final String startDate;
  final String endDate;
  final int total;
  final int pending;
  final int reviewed;

  const WellnessThisWeekCheckinsModel({
    required this.startDate,
    required this.endDate,
    required this.total,
    required this.pending,
    required this.reviewed,
  });

  factory WellnessThisWeekCheckinsModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessThisWeekCheckinsModel(
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      total: parseInt(json['total']),
      pending: parseInt(json['pending']),
      reviewed: parseInt(json['reviewed']),
    );
  }
}

class WellnessCheckinHabitModel {
  final String name;
  final Map<String, String> entries;

  const WellnessCheckinHabitModel({
    required this.name,
    required this.entries,
  });

  factory WellnessCheckinHabitModel.fromJson(Map<dynamic, dynamic> json) {
    final rawEntries = json['entries'];
    final map = <String, String>{};
    if (rawEntries is Map) {
      rawEntries.forEach((k, v) {
        map[k.toString()] = v?.toString() ?? '';
      });
    }
    return WellnessCheckinHabitModel(
      name: json['name']?.toString() ?? '',
      entries: map,
    );
  }
}

class WellnessCheckinReadyModel {
  final int id;
  final int clientId;
  final String clientName;
  final String planName;
  final String dueDate;
  final String status;
  final String statusLabel;
  final int habitCompletionPct;
  final int habitsCompleted;
  final int habitsTotal;
  final List<WellnessCheckinHabitModel> habits;
  final String clientNote;
  final String coachFeedback;
  final String? nextCheckinDate;
  final String? submittedAt;
  final String? reviewedAt;

  const WellnessCheckinReadyModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.planName,
    required this.dueDate,
    required this.status,
    required this.statusLabel,
    required this.habitCompletionPct,
    required this.habitsCompleted,
    required this.habitsTotal,
    required this.habits,
    required this.clientNote,
    required this.coachFeedback,
    this.nextCheckinDate,
    this.submittedAt,
    this.reviewedAt,
  });

  factory WellnessCheckinReadyModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final rawHabits = json['habits'];
    final habitsList = rawHabits is List
        ? rawHabits
            .whereType<Map>()
            .map((e) => WellnessCheckinHabitModel.fromJson(e))
            .toList()
        : <WellnessCheckinHabitModel>[];

    return WellnessCheckinReadyModel(
      id: parseInt(json['id']),
      clientId: parseInt(json['client_id']),
      clientName: json['client_name']?.toString() ?? '',
      planName: json['plan_name']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      statusLabel: json['status_label']?.toString() ?? '',
      habitCompletionPct: parseInt(json['habit_completion_pct']),
      habitsCompleted: parseInt(json['habits_completed']),
      habitsTotal: parseInt(json['habits_total']),
      habits: habitsList,
      clientNote: json['client_note']?.toString() ?? '',
      coachFeedback: json['coach_feedback']?.toString() ?? '',
      nextCheckinDate: json['next_checkin_date']?.toString(),
      submittedAt: json['submitted_at']?.toString(),
      reviewedAt: json['reviewed_at']?.toString(),
    );
  }
}

class WellnessUpcomingCheckinModel {
  final int id;
  final int clientId;
  final String clientName;
  final String planName;
  final String dueDate;
  final String status;

  const WellnessUpcomingCheckinModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.planName,
    required this.dueDate,
    required this.status,
  });

  factory WellnessUpcomingCheckinModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessUpcomingCheckinModel(
      id: parseInt(json['id']),
      clientId: parseInt(json['client_id']),
      clientName: json['client_name']?.toString() ?? '',
      planName: json['plan_name']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class WellnessHomeModel {
  final int id;
  final String role;
  final String roleLabel;
  final String homeRoute;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profilePhotoUrl;
  final String qualifications;
  final String certifications;
  final String specialties;
  final String verificationStatus;
  final bool isApproved;
  final int unreadNotifications;
  final WellnessThisWeekCheckinsModel? thisWeekCheckins;
  final WellnessCheckinReadyModel? checkinReadyToReview;
  final List<WellnessUpcomingCheckinModel> upcomingCheckins;

  const WellnessHomeModel({
    required this.id,
    required this.role,
    required this.roleLabel,
    required this.homeRoute,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profilePhotoUrl,
    required this.qualifications,
    required this.certifications,
    required this.specialties,
    required this.verificationStatus,
    required this.isApproved,
    required this.unreadNotifications,
    this.thisWeekCheckins,
    this.checkinReadyToReview,
    required this.upcomingCheckins,
  });

  factory WellnessHomeModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final rawUpcoming = json['upcoming_checkins'];
    final upcoming = rawUpcoming is List
        ? rawUpcoming
            .whereType<Map>()
            .map((e) => WellnessUpcomingCheckinModel.fromJson(e))
            .toList()
        : <WellnessUpcomingCheckinModel>[];

    final photo = json['profile_photo_url']?.toString();

    return WellnessHomeModel(
      id: parseInt(json['id']),
      role: json['role']?.toString() ?? '',
      roleLabel: json['role_label']?.toString() ?? '',
      homeRoute: json['home_route']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      profilePhotoUrl: (photo != null && photo.isNotEmpty) ? photo : null,
      qualifications: json['qualifications']?.toString() ?? '',
      certifications: json['certifications']?.toString() ?? '',
      specialties: json['specialties']?.toString() ?? '',
      verificationStatus: json['verification_status']?.toString() ?? '',
      isApproved: json['is_approved'] == true,
      unreadNotifications: parseInt(json['unread_notifications']),
      thisWeekCheckins: json['this_week_checkins'] is Map
          ? WellnessThisWeekCheckinsModel.fromJson(
              json['this_week_checkins'] as Map,
            )
          : null,
      checkinReadyToReview: json['checkin_ready_to_review'] is Map
          ? WellnessCheckinReadyModel.fromJson(
              json['checkin_ready_to_review'] as Map,
            )
          : null,
      upcomingCheckins: upcoming,
    );
  }
}
