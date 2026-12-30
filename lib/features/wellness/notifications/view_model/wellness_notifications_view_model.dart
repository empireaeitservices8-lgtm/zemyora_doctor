import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/wellness/notifications/model/wellness_notifications_model.dart';
import 'package:zemyora_doctor/features/wellness/notifications/repository/wellness_notifications_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum WellnessNotificationIconType { document, leaf, calendar, check }

class WellnessNotificationItem {
  final int id;
  final String title;
  final String subtitle;
  final WellnessNotificationIconType iconType;
  final bool isToday;
  final bool isUnread;

  const WellnessNotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconType,
    required this.isToday,
    this.isUnread = false,
  });

  WellnessNotificationItem copyWith({bool? isUnread}) {
    return WellnessNotificationItem(
      id: id,
      title: title,
      subtitle: subtitle,
      iconType: iconType,
      isToday: isToday,
      isUnread: isUnread ?? this.isUnread,
    );
  }

  IconData get iconData => switch (iconType) {
        WellnessNotificationIconType.document => Icons.description_outlined,
        WellnessNotificationIconType.leaf => Icons.eco_outlined,
        WellnessNotificationIconType.calendar => Icons.calendar_today_outlined,
        WellnessNotificationIconType.check => Icons.check_rounded,
      };
}

class WellnessNotificationsViewModel extends ViewModel {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final WellnessNotificationsRepository _repository;
  final List<WellnessNotificationItem> _items = [];

  WellnessNotificationsViewModel({WellnessNotificationsRepository? repository})
      : _repository = repository ?? WellnessNotificationsRepository();

  List<WellnessNotificationItem> get todayItems =>
      _items.where((e) => e.isToday).toList();

  List<WellnessNotificationItem> get earlierItems =>
      _items.where((e) => !e.isToday).toList();

  bool get hasUnread => _items.any((e) => e.isUnread);

  WellnessNotificationIconType _inferIcon(WellnessNotificationApiItem item) {
    final text = '${item.title} ${item.category}'.toLowerCase();
    if (text.contains('plan') || text.contains('request')) {
      return WellnessNotificationIconType.leaf;
    }
    if (text.contains('check-in') ||
        text.contains('due') ||
        text.contains('schedule')) {
      return WellnessNotificationIconType.calendar;
    }
    if (text.contains('updated') || text.contains('approved')) {
      return WellnessNotificationIconType.check;
    }
    return WellnessNotificationIconType.document;
  }

  String _formatSubtitle(WellnessNotificationApiItem item, bool isToday) {
    final dt = DateTime.tryParse(item.createdAt)?.toLocal();
    if (dt == null) return item.body;
    String timePart;
    if (isToday) {
      final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final m = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      timePart = '$h:$m $period';
    } else {
      timePart = '${dt.day} ${_shortMonths[dt.month - 1]}';
    }
    if (item.body.trim().isEmpty) return timePart;
    return '${item.body.trim()} • $timePart';
  }

  Future<void> fetchNotifications({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getNotifications(
        onSuccess: (response) {
          _items
            ..clear()
            ..addAll(
              response.today.map(
                (e) => WellnessNotificationItem(
                  id: e.id,
                  title: e.title,
                  subtitle: _formatSubtitle(e, true),
                  iconType: _inferIcon(e),
                  isToday: true,
                  isUnread: !e.isRead,
                ),
              ),
            )
            ..addAll(
              response.earlier.map(
                (e) => WellnessNotificationItem(
                  id: e.id,
                  title: e.title,
                  subtitle: _formatSubtitle(e, false),
                  iconType: _inferIcon(e),
                  isToday: false,
                  isUnread: !e.isRead,
                ),
              ),
            );
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load notifications.',
              isError: true,
            );
          }
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void markRead(int id) {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx != -1 && _items[idx].isUnread) {
      _items[idx] = _items[idx].copyWith(isUnread: false);
      notifyListeners();
    }
  }

  void markAllRead() {
    if (!hasUnread) return;
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isUnread: false);
    }
    showToast('All notifications marked as read.');
    notifyListeners();
  }
}
