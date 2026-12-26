import 'package:zemyora_doctor/features/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class AppointmentDetailsViewModel extends ViewModel {
  final AppointmentItem appointment;

  AppointmentDetailsViewModel({required this.appointment});

  String get bookingSubtitle => 'Booking • ${appointment.bookingId}';
  String get patientMeta =>
      '${appointment.age} yrs • ${appointment.gender} • ${appointment.country}';

  bool get isAudio => appointment.mode.toLowerCase() == 'audio';

  String get scheduledTitle =>
      isAudio ? 'Scheduled audio call' : 'Scheduled video call';

  String get scheduleRange => '24 Dec • ${appointment.timeLabel} IST';

  PatientItem toPatientItem() {
    return PatientItem(
      id: appointment.bookingId,
      name: appointment.patientName,
      age: appointment.age,
      gender: appointment.gender,
      statusTag: appointment.visitType,
      lastConsultation: '17 December',
      showInitialsOnly: appointment.showInitialsOnly,
    );
  }
}
