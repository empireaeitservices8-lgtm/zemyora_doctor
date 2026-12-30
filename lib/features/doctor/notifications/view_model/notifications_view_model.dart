import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/notifications/model/notification_model.dart';
import 'package:zemyora_doctor/features/doctor/notifications/repository/notifications_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class NotificationsViewModel extends ViewModel {
  final NotificationsRepository _repository;

  List<NotificationItemModel> _notifications = [];
  List<String> _enabledCategories = [];
  String? _selectedCategory;
  int _unreadCount = 0;
  String? _errorMessage;

  NotificationsViewModel({NotificationsRepository? repository})
      : _repository = repository ?? NotificationsRepository() {
    fetchNotifications();
  }

  String get dateSubtitle =>
      'Today • ${DateFormat('d MMMM').format(DateTime.now())}';

  List<String> get enabledCategories => List.unmodifiable(_enabledCategories);
  String? get selectedCategory => _selectedCategory;

  List<NotificationItemModel> get notifications {
    if (_selectedCategory == null) {
      return List.unmodifiable(_notifications);
    }
    return List.unmodifiable(
      _notifications.where(
        (n) => n.category.toLowerCase() == _selectedCategory!.toLowerCase(),
      ),
    );
  }

  int get unreadCount => _unreadCount;
  String? get errorMessage => _errorMessage;

  void selectCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  String formatCategoryLabel(String category) {
    switch (category.toLowerCase()) {
      case 'new_booking_requests':
        return 'New booking requests';
      case 'appointment_reminders':
        return 'Appointment reminders';
      case 'booking_changes':
        return 'Booking changes';
      case 'follow_up_reminders':
        return 'Follow-up reminders';
      case 'pending_care_documents':
        return 'Pending care documents';
      case 'product_updates':
        return 'Product updates';
      default:
        final words = category.split('_').where((w) => w.isNotEmpty).toList();
        if (words.isEmpty) return category;
        return words
            .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    }
  }

  List<NotificationItemModel> notificationsForCategory(String category) {
    return _notifications
        .where((n) => n.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  int unreadCountForCategory(String category) {
    return notificationsForCategory(category).where((n) => !n.isRead).length;
  }

  void toggleCategory(String category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    notifyListeners();
  }

  Future<void> fetchNotifications() async {
    if (isLoading) return;
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getNotifications(
        onSuccess: (response) {
          _notifications = List<NotificationItemModel>.from(response.results);
          _enabledCategories = List<String>.from(response.enabledCategories);
          if (_selectedCategory != null &&
              !_enabledCategories.contains(_selectedCategory)) {
            _selectedCategory = null;
          }
          _unreadCount = response.unreadCount;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load notifications.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(NotificationItemModel target) async {
    final index = _notifications.indexWhere(
      (n) => (target.apiId != null && n.apiId == target.apiId) ||
          identical(n, target),
    );
    if (index < 0 || index >= _notifications.length) return;
    final item = _notifications[index];
    if (item.isRead) return;

    // Optimistic UI update
    _notifications[index] = item.copyWith(isRead: true);
    if (_unreadCount > 0) _unreadCount--;
    notifyListeners();

    final id = item.apiId;
    if (id == null) return;

    try {
      await _repository.markAsRead(
        notificationId: id,
        onSuccess: (response) {
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
        },
        onError: (error) {
          // Revert on failure
          _notifications[index] = item;
          _unreadCount++;
          notifyListeners();
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to mark notification as read.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    }
  }

  String formatCreatedAt(String iso) {
    if (iso.isEmpty) return '';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return '';
    return DateFormat('d MMM • hh:mm a').format(parsed);
  }
}
