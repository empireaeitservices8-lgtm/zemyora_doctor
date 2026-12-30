class WellnessNotificationApiItem {
  final int id;
  final String title;
  final String body;
  final String category;
  final bool isRead;
  final String createdAt;

  const WellnessNotificationApiItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.isRead,
    required this.createdAt,
  });

  WellnessNotificationApiItem copyWith({bool? isRead}) {
    return WellnessNotificationApiItem(
      id: id,
      title: title,
      body: body,
      category: category,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory WellnessNotificationApiItem.fromJson(Map<dynamic, dynamic> json) {
    return WellnessNotificationApiItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      isRead: json['is_read'] == true,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class WellnessNotificationsResponseModel {
  final int unreadCount;
  final List<WellnessNotificationApiItem> today;
  final List<WellnessNotificationApiItem> earlier;

  const WellnessNotificationsResponseModel({
    required this.unreadCount,
    required this.today,
    required this.earlier,
  });

  factory WellnessNotificationsResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    List<WellnessNotificationApiItem> parseList(dynamic raw) {
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => WellnessNotificationApiItem.fromJson(e))
            .toList();
      }
      return const [];
    }

    return WellnessNotificationsResponseModel(
      unreadCount: json['unread_count'] is int
          ? json['unread_count'] as int
          : int.tryParse(json['unread_count']?.toString() ?? '') ?? 0,
      today: parseList(json['today']),
      earlier: parseList(json['earlier']),
    );
  }
}
