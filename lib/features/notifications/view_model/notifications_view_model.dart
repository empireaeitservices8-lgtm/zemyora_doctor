import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/notifications/model/notification_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class NotificationsViewModel extends ViewModel {
  final String dateSubtitle = 'Today • 24 December';

  final List<NotificationItemModel> _notifications = [
    const NotificationItemModel(
      id: '1',
      title: 'Appointment reminder',
      subtitle: 'Anjali • starts at 10:30 AM',
      icon: Icons.notifications_none_rounded,
    ),
    const NotificationItemModel(
      id: '2',
      title: 'Appointment reminder',
      subtitle: 'Rahul M • Starts at 11:00 AM',
      icon: Icons.description_outlined,
    ),
    const NotificationItemModel(
      id: '3',
      title: 'Follow-up booked',
      subtitle: 'Anjali • 30 December',
      icon: Icons.calendar_today_outlined,
    ),
    const NotificationItemModel(
      id: '4',
      title: 'Credential review',
      subtitle: 'Authorisation update requested',
      icon: Icons.verified_user_outlined,
    ),
  ];

  List<NotificationItemModel> get notifications =>
      List.unmodifiable(_notifications);

  void markAsRead(int index) {
    if (index < 0 || index >= _notifications.length) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }
}
