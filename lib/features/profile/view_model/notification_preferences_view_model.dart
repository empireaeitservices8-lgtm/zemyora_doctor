import 'package:flutter/material.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class NotificationPreferencesViewModel extends ViewModel {
  bool newBookingRequests = true;
  bool appointmentReminders = true;
  bool bookingChanges = true;
  bool followUpReminders = true;
  bool pendingCareDocuments = true;
  bool productUpdates = false;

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

  void savePreferences(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification preferences saved')),
    );
    Navigator.pop(context);
  }
}
