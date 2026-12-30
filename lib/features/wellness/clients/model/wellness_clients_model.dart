class WellnessClientsCountsModel {
  final int all;
  final int active;

  const WellnessClientsCountsModel({
    required this.all,
    required this.active,
  });

  factory WellnessClientsCountsModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessClientsCountsModel(
      all: parseInt(json['all']),
      active: parseInt(json['active']),
    );
  }
}

class WellnessClientApiItem {
  final int id;
  final String name;
  final String initials;
  final String subtitle;
  final String status;
  final String statusLabel;
  final String activityText;

  const WellnessClientApiItem({
    required this.id,
    required this.name,
    required this.initials,
    required this.subtitle,
    required this.status,
    required this.statusLabel,
    required this.activityText,
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory WellnessClientApiItem.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final name = json['name']?.toString() ?? '';
    final rawInitials = json['initials']?.toString() ?? '';

    return WellnessClientApiItem(
      id: parseInt(json['id']),
      name: name,
      initials: rawInitials.isNotEmpty
          ? rawInitials
          : (name.isNotEmpty ? name[0].toUpperCase() : '?'),
      subtitle: json['subtitle']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      statusLabel: json['status_label']?.toString() ?? '',
      activityText: json['activity_text']?.toString() ?? '',
    );
  }
}

class WellnessClientsResponseModel {
  final String tab;
  final WellnessClientsCountsModel counts;
  final int count;
  final List<WellnessClientApiItem> results;

  const WellnessClientsResponseModel({
    required this.tab,
    required this.counts,
    required this.count,
    required this.results,
  });

  factory WellnessClientsResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawResults = json['results'];
    final list = rawResults is List
        ? rawResults
            .whereType<Map>()
            .map((e) => WellnessClientApiItem.fromJson(e))
            .toList()
        : <WellnessClientApiItem>[];

    final counts = json['counts'] is Map
        ? WellnessClientsCountsModel.fromJson(json['counts'] as Map)
        : WellnessClientsCountsModel(
            all: list.length,
            active: list.where((e) => e.isActive).length,
          );

    return WellnessClientsResponseModel(
      tab: json['tab']?.toString() ?? 'ALL',
      counts: counts,
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? list.length,
      results: list,
    );
  }
}

class WellnessHabitCompletionModel {
  final int completed;
  final int total;
  final int percentage;

  const WellnessHabitCompletionModel({
    required this.completed,
    required this.total,
    required this.percentage,
  });

  factory WellnessHabitCompletionModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessHabitCompletionModel(
      completed: parseInt(json['completed']),
      total: parseInt(json['total']),
      percentage: parseInt(json['percentage']),
    );
  }
}

class WellnessDailyHabitApiModel {
  final String name;
  final String description;
  final String frequency;
  final String timeOfDay;

  const WellnessDailyHabitApiModel({
    required this.name,
    required this.description,
    required this.frequency,
    required this.timeOfDay,
  });

  factory WellnessDailyHabitApiModel.fromJson(Map<dynamic, dynamic> json) {
    return WellnessDailyHabitApiModel(
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? 'Every day',
      timeOfDay: json['time_of_day']?.toString() ?? 'Morning',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'frequency': frequency,
        'time_of_day': timeOfDay,
      };
}

class WellnessAssignedPlanApiModel {
  final int id;
  final String name;
  final String wellnessGoal;
  final String startDate;
  final String endDate;
  final int durationDays;
  final String status;
  final List<WellnessDailyHabitApiModel> dailyHabits;
  final String dailyReminder;
  final String nextCheckinDate;
  final WellnessHabitCompletionModel? weeklyHabitCompletion;
  final String weeklyProgressNote;

  const WellnessAssignedPlanApiModel({
    required this.id,
    required this.name,
    required this.wellnessGoal,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.status,
    required this.dailyHabits,
    required this.dailyReminder,
    required this.nextCheckinDate,
    this.weeklyHabitCompletion,
    required this.weeklyProgressNote,
  });

  factory WellnessAssignedPlanApiModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final rawHabits = json['daily_habits'];
    final habits = rawHabits is List
        ? rawHabits
            .whereType<Map>()
            .map((e) => WellnessDailyHabitApiModel.fromJson(e))
            .toList()
        : <WellnessDailyHabitApiModel>[];

    return WellnessAssignedPlanApiModel(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      wellnessGoal: json['wellness_goal']?.toString() ?? '',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      durationDays: parseInt(json['duration_days']),
      status: json['status']?.toString() ?? 'ACTIVE',
      dailyHabits: habits,
      dailyReminder: json['daily_reminder']?.toString() ?? '07:00 AM',
      nextCheckinDate: json['next_checkin_date']?.toString() ?? '',
      weeklyHabitCompletion: json['weekly_habit_completion'] is Map
          ? WellnessHabitCompletionModel.fromJson(
              json['weekly_habit_completion'] as Map,
            )
          : null,
      weeklyProgressNote: json['weekly_progress_note']?.toString() ?? '',
    );
  }
}

class WellnessLastCoachingSessionApiModel {
  final String title;
  final String sessionFormat;
  final String completedAt;
  final String summary;
  final String recommendedCheckinDate;

  const WellnessLastCoachingSessionApiModel({
    required this.title,
    required this.sessionFormat,
    required this.completedAt,
    required this.summary,
    required this.recommendedCheckinDate,
  });

  factory WellnessLastCoachingSessionApiModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    return WellnessLastCoachingSessionApiModel(
      title: json['title']?.toString() ?? '',
      sessionFormat: json['session_format']?.toString() ?? '',
      completedAt: json['completed_at']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      recommendedCheckinDate:
          json['recommended_checkin_date']?.toString() ?? '',
    );
  }
}

class WellnessClientDetailModel {
  final int id;
  final String name;
  final String country;
  final String status;
  final String statusLabel;
  final String wellnessGoal;
  final WellnessAssignedPlanApiModel? assignedPlan;
  final WellnessHabitCompletionModel? weeklyHabitCompletion;
  final WellnessLastCoachingSessionApiModel? lastCoachingSession;
  final String weeklyProgressNote;

  const WellnessClientDetailModel({
    required this.id,
    required this.name,
    required this.country,
    required this.status,
    required this.statusLabel,
    required this.wellnessGoal,
    this.assignedPlan,
    this.weeklyHabitCompletion,
    this.lastCoachingSession,
    required this.weeklyProgressNote,
  });

  factory WellnessClientDetailModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessClientDetailModel(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      statusLabel: json['status_label']?.toString() ?? '',
      wellnessGoal: json['wellness_goal']?.toString() ?? '',
      assignedPlan: json['assigned_plan'] is Map
          ? WellnessAssignedPlanApiModel.fromJson(json['assigned_plan'] as Map)
          : null,
      weeklyHabitCompletion: json['weekly_habit_completion'] is Map
          ? WellnessHabitCompletionModel.fromJson(
              json['weekly_habit_completion'] as Map,
            )
          : null,
      lastCoachingSession: json['last_coaching_session'] is Map
          ? WellnessLastCoachingSessionApiModel.fromJson(
              json['last_coaching_session'] as Map,
            )
          : null,
      weeklyProgressNote: json['weekly_progress_note']?.toString() ?? '',
    );
  }
}

class WellnessLastSessionDetailResponseModel {
  final int clientId;
  final String clientName;
  final String country;
  final String statusLabel;
  final String title;
  final String sessionFormat;
  final String completedAt;
  final String summary;
  final String recommendedCheckinDate;

  const WellnessLastSessionDetailResponseModel({
    required this.clientId,
    required this.clientName,
    required this.country,
    required this.statusLabel,
    required this.title,
    required this.sessionFormat,
    required this.completedAt,
    required this.summary,
    required this.recommendedCheckinDate,
  });

  factory WellnessLastSessionDetailResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessLastSessionDetailResponseModel(
      clientId: parseInt(json['client_id']),
      clientName: json['client_name']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      statusLabel: json['status_label']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      sessionFormat: json['session_format']?.toString() ?? '',
      completedAt: json['completed_at']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      recommendedCheckinDate:
          json['recommended_checkin_date']?.toString() ?? '',
    );
  }
}
