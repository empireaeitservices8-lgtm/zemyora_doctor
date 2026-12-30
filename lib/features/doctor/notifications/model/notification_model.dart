import 'package:flutter/material.dart';

class NotificationItemModel {
  final int? apiId;
  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String createdAt;
  final IconData icon;
  final bool isRead;

  const NotificationItemModel({
    this.apiId,
    required this.id,
    this.category = '',
    required this.title,
    required this.subtitle,
    this.createdAt = '',
    required this.icon,
    this.isRead = false,
  });

  NotificationItemModel copyWith({bool? isRead}) {
    return NotificationItemModel(
      apiId: apiId,
      id: id,
      category: category,
      title: title,
      subtitle: subtitle,
      createdAt: createdAt,
      icon: icon,
      isRead: isRead ?? this.isRead,
    );
  }

  factory NotificationItemModel.fromJson(Map<dynamic, dynamic> json) {
    final parsedId = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '');
    final category = json['category']?.toString() ?? '';

    return NotificationItemModel(
      apiId: parsedId,
      id: parsedId?.toString() ?? '',
      category: category,
      title: json['title']?.toString() ?? '',
      subtitle: json['body']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      icon: iconForCategory(category),
      isRead: json['is_read'] == true,
    );
  }

  static IconData iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'new_booking_requests':
        return Icons.calendar_today_outlined;
      case 'appointment_reminders':
        return Icons.notifications_none_rounded;
      case 'booking_changes':
        return Icons.event_repeat_rounded;
      case 'follow_up_reminders':
        return Icons.access_time_rounded;
      case 'pending_care_documents':
        return Icons.description_outlined;
      case 'product_updates':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }
}

class NotificationsListResponseModel {
  final List<String> enabledCategories;
  final int unreadCount;
  final int count;
  final List<NotificationItemModel> results;

  const NotificationsListResponseModel({
    required this.enabledCategories,
    required this.unreadCount,
    required this.count,
    required this.results,
  });

  factory NotificationsListResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawCats = json['enabled_categories'];
    final cats = rawCats is List
        ? rawCats.map((e) => e.toString()).toList()
        : <String>[];

    final rawResults = json['results'];
    final list = rawResults is List
        ? rawResults
            .whereType<Map>()
            .map((e) => NotificationItemModel.fromJson(e))
            .toList()
        : <NotificationItemModel>[];

    int parseInt(dynamic value, [int fallback = 0]) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return NotificationsListResponseModel(
      enabledCategories: cats,
      unreadCount: parseInt(json['unread_count']),
      count: parseInt(json['count'], list.length),
      results: list,
    );
  }
}

class MarkNotificationReadResponseModel {
  final String message;
  final int? id;
  final bool isRead;

  const MarkNotificationReadResponseModel({
    required this.message,
    this.id,
    required this.isRead,
  });

  factory MarkNotificationReadResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    return MarkNotificationReadResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      isRead: json['is_read'] == true,
    );
  }
}
