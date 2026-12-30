class WellnessScheduleResultItem {
  final int id;
  final int clientId;
  final String clientName;
  final String planName;
  final String dueDate;
  final String status;
  final int habitsDoneToday;
  final int habitsTotal;

  const WellnessScheduleResultItem({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.planName,
    required this.dueDate,
    required this.status,
    required this.habitsDoneToday,
    required this.habitsTotal,
  });

  factory WellnessScheduleResultItem.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return WellnessScheduleResultItem(
      id: parseInt(json['id']),
      clientId: parseInt(json['client_id']),
      clientName: json['client_name']?.toString() ?? '',
      planName: json['plan_name']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      habitsDoneToday: parseInt(json['habits_done_today']),
      habitsTotal: parseInt(json['habits_total']),
    );
  }
}

class WellnessScheduleResponseModel {
  final Set<String> activeDates;
  final Set<String> dueDates;
  final Set<String> completedDates;
  final int count;
  final List<WellnessScheduleResultItem> results;

  const WellnessScheduleResponseModel({
    required this.activeDates,
    required this.dueDates,
    required this.completedDates,
    required this.count,
    required this.results,
  });

  factory WellnessScheduleResponseModel.fromJson(Map<dynamic, dynamic> json) {
    Set<String> parseSet(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).toSet();
      }
      return const {};
    }

    final rawResults = json['results'];
    final list = rawResults is List
        ? rawResults
            .whereType<Map>()
            .map((e) => WellnessScheduleResultItem.fromJson(e))
            .toList()
        : <WellnessScheduleResultItem>[];

    return WellnessScheduleResponseModel(
      activeDates: parseSet(json['active_dates']),
      dueDates: parseSet(json['due_dates']),
      completedDates: parseSet(json['completed_dates']),
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? list.length,
      results: list,
    );
  }
}
