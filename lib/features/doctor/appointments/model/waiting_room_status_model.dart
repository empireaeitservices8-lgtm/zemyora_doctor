import 'package:zemyora_doctor/features/doctor/appointments/model/appointment_detail_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';

class WaitingRoomStatusModel {
  final int? appointmentId;
  final String bookingCode;
  final String mode;
  final bool doctorJoined;
  final String doctorJoinedAt;
  final bool patientJoined;
  final String patientJoinedAt;
  final String waitingStatus;
  final bool readyForCall;
  final String message;
  final AppointmentDetailPatientModel? patient;
  final StartConsultationResponseModel? call;

  const WaitingRoomStatusModel({
    this.appointmentId,
    required this.bookingCode,
    required this.mode,
    required this.doctorJoined,
    required this.doctorJoinedAt,
    required this.patientJoined,
    required this.patientJoinedAt,
    required this.waitingStatus,
    required this.readyForCall,
    required this.message,
    this.patient,
    this.call,
  });

  factory WaitingRoomStatusModel.fromJson(Map<dynamic, dynamic> json) {
    return WaitingRoomStatusModel(
      appointmentId: json['appointment_id'] is int
          ? json['appointment_id'] as int
          : int.tryParse(json['appointment_id']?.toString() ?? ''),
      bookingCode: json['booking_code']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'VIDEO',
      doctorJoined: json['doctor_joined'] == true,
      doctorJoinedAt: json['doctor_joined_at']?.toString() ?? '',
      patientJoined: json['patient_joined'] == true,
      patientJoinedAt: json['patient_joined_at']?.toString() ?? '',
      waitingStatus: json['waiting_status']?.toString() ?? '',
      readyForCall:
          json['ready_for_call'] == true || json['can_start_call'] == true,
      message: json['message']?.toString() ?? '',
      patient: json['patient'] is Map
          ? AppointmentDetailPatientModel.fromJson(json['patient'] as Map)
          : null,
      call: json['call'] is Map
          ? StartConsultationResponseModel.fromJson(json['call'] as Map)
          : null,
    );
  }
}
