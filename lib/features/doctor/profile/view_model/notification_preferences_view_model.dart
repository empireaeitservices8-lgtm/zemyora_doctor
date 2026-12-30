import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/notification_preferences_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/repository/profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class NotificationPreferencesViewModel extends ViewModel {
  final ProfileRepository _repository;

  bool newBookingRequests = true;
  bool appointmentReminders = true;
  bool bookingChanges = true;
  bool followUpReminders = true;
  bool pendingCareDocuments = true;
  bool productUpdates = false;
  bool _isLoadingPrefs = false;

  NotificationPreferencesViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository() {
    fetchPreferences();
  }

  bool get isLoadingPrefs => _isLoadingPrefs;

  void _applyModel(NotificationPreferencesModel data) {
    newBookingRequests = data.newBookingRequests;
    appointmentReminders = data.appointmentReminders;
    bookingChanges = data.bookingChanges;
    followUpReminders = data.followUpReminders;
    pendingCareDocuments = data.pendingCareDocuments;
    productUpdates = data.productUpdates;
  }

  Future<void> fetchPreferences() async {
    if (_isLoadingPrefs) return;
    _isLoadingPrefs = true;
    notifyListeners();

    try {
      await _repository.getNotificationPreferences(
        onSuccess: (data) {
          _applyModel(data);
        },
        onError: (_) {
          // Keep current defaults if fetch fails
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingPrefs = false;
      notifyListeners();
    }
  }

  void setNewBookingRequests(bool v) {
    newBookingRequests = v;
    notifyListeners();
  }

  void setAppointmentReminders(bool v) {
    appointmentReminders = v;
    notifyListeners();
  }

  void setBookingChanges(bool v) {
    bookingChanges = v;
    notifyListeners();
  }

  void setFollowUpReminders(bool v) {
    followUpReminders = v;
    notifyListeners();
  }

  void setPendingCareDocuments(bool v) {
    pendingCareDocuments = v;
    notifyListeners();
  }

  void setProductUpdates(bool v) {
    productUpdates = v;
    notifyListeners();
  }

  Future<void> savePreferences(BuildContext context) async {
    if (isLoading) return;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveNotificationPreferences(
        request: NotificationPreferencesModel(
          newBookingRequests: newBookingRequests,
          appointmentReminders: appointmentReminders,
          bookingChanges: bookingChanges,
          followUpReminders: followUpReminders,
          pendingCareDocuments: pendingCareDocuments,
          productUpdates: productUpdates,
        ),
        onSuccess: (response) {
          _applyModel(response);
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Notification preferences saved successfully.',
          );
          if (context.mounted) {
            Navigator.pop(context);
          }
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save notification preferences.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
