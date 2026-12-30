import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class BookingRequestDetailsViewModel extends ViewModel {
  final BookingRequestModel request;

  DateTime _selectedDate = DateTime(2026, 12, 26);
  late String _selectedSlot;

  final List<TimeSlotOption> timeSlots = const [
    TimeSlotOption(label: '09:00 AM', isAvailable: true),
    TimeSlotOption(label: '10:00 AM', isAvailable: false),
    TimeSlotOption(label: '10:30 AM', isAvailable: true),
    TimeSlotOption(label: '11:00 AM', isAvailable: true),
    TimeSlotOption(label: '02:00 PM', isAvailable: true),
    TimeSlotOption(label: '03:30 PM', isAvailable: true),
  ];

  BookingRequestDetailsViewModel({required this.request}) {
    _selectedSlot = request.requestedTime;
  }

  DateTime get selectedDate => _selectedDate;
  String get selectedSlot => _selectedSlot;

  String get formattedSelectedDate =>
      DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate);

  bool get matchesRequestedTime => _selectedSlot == request.requestedTime;

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void selectSlot(TimeSlotOption slot) {
    if (!slot.isAvailable) return;
    _selectedSlot = slot.label;
    notifyListeners();
  }

  void declineRequest(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Declined request ${request.requestId}'),
      ),
    );
    Navigator.pop(context);
  }

  void scheduleConsultation(BuildContext context) {
    final msg = matchesRequestedTime
        ? 'Scheduled ${request.patientName} at $_selectedSlot IST'
        : 'Proposed $_selectedSlot IST to ${request.patientName}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
    Navigator.pop(context);
  }
}
