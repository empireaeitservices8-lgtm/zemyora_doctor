class AppointmentDetailModel {
  final int? id;
  final String bookingCode;
  final String status;
  final bool isNewBooking;
  final String mode;
  final String visitType;
  final String startAtUtc;
  final String endAtUtc;
  final AppointmentDetailPatientModel? patient;
  final String concernTitle;
  final String concernNotes;
  final String consultationInstructions;

  const AppointmentDetailModel({
    this.id,
    required this.bookingCode,
    required this.status,
    required this.isNewBooking,
    required this.mode,
    required this.visitType,
    required this.startAtUtc,
    required this.endAtUtc,
    this.patient,
    required this.concernTitle,
    required this.concernNotes,
    required this.consultationInstructions,
  });

  factory AppointmentDetailModel.fromJson(Map<dynamic, dynamic> json) {
    return AppointmentDetailModel(
      id: _parseNullableInt(json['id']),
      bookingCode: json['booking_code']?.toString() ?? '',
      status: json['status']?.toString() ?? 'CONFIRMED',
      isNewBooking: json['is_new_booking'] == true,
      mode: json['mode']?.toString() ?? 'VIDEO',
      visitType: json['visit_type']?.toString() ?? 'INITIAL',
      startAtUtc: json['start_at_utc']?.toString() ?? '',
      endAtUtc: json['end_at_utc']?.toString() ?? '',
      patient: json['patient'] is Map
          ? AppointmentDetailPatientModel.fromJson(json['patient'] as Map)
          : null,
      concernTitle: json['concern_title']?.toString() ?? '',
      concernNotes: json['concern_notes']?.toString() ?? '',
      consultationInstructions:
          json['consultation_instructions']?.toString() ?? '',
    );
  }
}

class AppointmentDetailPatientModel {
  final int? id;
  final String patientCode;
  final String fullName;
  final int age;
  final String gender;
  final String country;

  const AppointmentDetailPatientModel({
    this.id,
    required this.patientCode,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.country,
  });

  factory AppointmentDetailPatientModel.fromJson(Map<dynamic, dynamic> json) {
    return AppointmentDetailPatientModel(
      id: _parseNullableInt(json['id']),
      patientCode: json['patient_code']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      age: _parseInt(json['age']),
      gender: json['gender']?.toString() ?? '',
      country: json['country']?.toString() ?? 'IN',
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _parseNullableInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
}
