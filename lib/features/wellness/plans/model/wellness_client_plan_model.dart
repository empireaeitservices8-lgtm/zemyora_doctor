import 'package:zemyora_doctor/features/wellness/clients/model/wellness_clients_model.dart';

class WellnessSavePlanRequestModel {
  final String name;
  final String wellnessGoal;
  final String startDate;
  final int durationDays;
  final List<WellnessDailyHabitApiModel> dailyHabits;
  final String dailyReminder;
  final String nextCheckinDate;
  final String weeklyProgressNote;

  const WellnessSavePlanRequestModel({
    required this.name,
    required this.wellnessGoal,
    required this.startDate,
    required this.durationDays,
    required this.dailyHabits,
    required this.dailyReminder,
    required this.nextCheckinDate,
    this.weeklyProgressNote = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'wellness_goal': wellnessGoal,
        'start_date': startDate,
        'duration_days': durationDays,
        'daily_habits': dailyHabits.map((h) => h.toJson()).toList(),
        'daily_reminder': dailyReminder,
        'next_checkin_date': nextCheckinDate,
        'weekly_progress_note': weeklyProgressNote,
      };
}

class WellnessSavePlanResponseModel {
  final String message;
  final int clientId;
  final String clientName;
  final WellnessAssignedPlanApiModel? plan;

  const WellnessSavePlanResponseModel({
    required this.message,
    required this.clientId,
    required this.clientName,
    this.plan,
  });

  factory WellnessSavePlanResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return WellnessSavePlanResponseModel(
      message: json['message']?.toString() ?? '',
      clientId: json['client_id'] is int
          ? json['client_id'] as int
          : int.tryParse(json['client_id']?.toString() ?? '') ?? 0,
      clientName: json['client_name']?.toString() ?? '',
      plan: json['plan'] is Map
          ? WellnessAssignedPlanApiModel.fromJson(json['plan'] as Map)
          : null,
    );
  }
}
