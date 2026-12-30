class WellnessPlanRequestApiItem {
  final int id;
  final int clientId;
  final String clientName;
  final String initials;
  final String wellnessGoal;
  final String focusSummary;
  final String status;
  final String requestedAt;

  const WellnessPlanRequestApiItem({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.initials,
    required this.wellnessGoal,
    required this.focusSummary,
    required this.status,
    required this.requestedAt,
  });

  factory WellnessPlanRequestApiItem.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final name = json['client_name']?.toString() ?? '';
    final rawInitials = json['initials']?.toString() ?? '';

    return WellnessPlanRequestApiItem(
      id: parseInt(json['id']),
      clientId: parseInt(json['client_id']),
      clientName: name,
      initials: rawInitials.isNotEmpty
          ? rawInitials
          : (name.isNotEmpty ? name[0].toUpperCase() : '?'),
      wellnessGoal: json['wellness_goal']?.toString() ?? '',
      focusSummary: json['focus_summary']?.toString() ?? '',
      status: json['status']?.toString() ?? 'NEW',
      requestedAt: json['requested_at']?.toString() ?? '',
    );
  }
}

class WellnessPlanRequestsResponseModel {
  final int count;
  final List<WellnessPlanRequestApiItem> results;

  const WellnessPlanRequestsResponseModel({
    required this.count,
    required this.results,
  });

  factory WellnessPlanRequestsResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    final raw = json['results'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => WellnessPlanRequestApiItem.fromJson(e))
            .toList()
        : <WellnessPlanRequestApiItem>[];

    return WellnessPlanRequestsResponseModel(
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? items.length,
      results: items,
    );
  }
}
