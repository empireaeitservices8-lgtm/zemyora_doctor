import 'package:flutter/material.dart';

class NotificationItemModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isRead;

  const NotificationItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isRead = false,
  });

  NotificationItemModel copyWith({bool? isRead}) {
    return NotificationItemModel(
      id: id,
      title: title,
      subtitle: subtitle,
      icon: icon,
      isRead: isRead ?? this.isRead,
    );
  }
}
