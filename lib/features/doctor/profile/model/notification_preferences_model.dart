class NotificationPreferencesModel {
  final String message;
  final bool newBookingRequests;
  final bool appointmentReminders;
  final bool bookingChanges;
  final bool followUpReminders;
  final bool pendingCareDocuments;
  final bool productUpdates;
  final String appLanguage;

  const NotificationPreferencesModel({
    this.message = '',
    required this.newBookingRequests,
    required this.appointmentReminders,
    required this.bookingChanges,
    required this.followUpReminders,
    required this.pendingCareDocuments,
    required this.productUpdates,
    this.appLanguage = 'en',
  });

  Map<String, dynamic> toJson() => {
        'new_booking_requests': newBookingRequests,
        'appointment_reminders': appointmentReminders,
        'booking_changes': bookingChanges,
        'follow_up_reminders': followUpReminders,
        'pending_care_documents': pendingCareDocuments,
        'product_updates': productUpdates,
      };

  factory NotificationPreferencesModel.fromJson(Map<dynamic, dynamic> json) {
    return NotificationPreferencesModel(
      message: json['message']?.toString() ?? '',
      newBookingRequests: json['new_booking_requests'] == true,
      appointmentReminders: json['appointment_reminders'] == true,
      bookingChanges: json['booking_changes'] == true,
      followUpReminders: json['follow_up_reminders'] == true,
      pendingCareDocuments: json['pending_care_documents'] == true,
      productUpdates: json['product_updates'] == true,
      appLanguage: json['app_language']?.toString() ?? 'en',
    );
  }
}
