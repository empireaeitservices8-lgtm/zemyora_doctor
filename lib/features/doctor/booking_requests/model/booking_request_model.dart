import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';

enum BookingRequestStatus { pending, confirmed, declined }

class TimeSlotOption {
  final String label;
  final bool isAvailable;

  const TimeSlotOption({
    required this.label,
    this.isAvailable = true,
  });
}

class BookingRequestModel {
  final String requestId;
  final String patientName;
  final int age;
  final String gender;
  final String country;
  final String mode;
  final String visitType;
  final String shortDate;
  final String fullDate;
  final String requestedTime;
  final String requestedRange;
  final String reasonForVisit;
  final BookingRequestStatus status;

  const BookingRequestModel({
    required this.requestId,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.country,
    required this.mode,
    required this.visitType,
    required this.shortDate,
    required this.fullDate,
    required this.requestedTime,
    required this.requestedRange,
    required this.reasonForVisit,
    this.status = BookingRequestStatus.pending,
  });

  String get patientMeta => '$age yrs • $gender • $country';
  String get modeBadge => '$mode • $visitType';

  PatientItem toPatientItem() {
    return PatientItem(
      id: requestId,
      name: patientName,
      age: age,
      gender: gender,
      statusTag: visitType,
      lastConsultation: 'New request',
      showInitialsOnly: false,
    );
  }
}
