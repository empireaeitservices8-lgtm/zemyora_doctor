import 'package:zemyora_doctor/features/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class UpcomingTodayItem {
  final String name;
  final String timeAndMode;
  final String tag;
  final bool isInternational;
  final bool isAudio;

  const UpcomingTodayItem({
    required this.name,
    required this.timeAndMode,
    required this.tag,
    this.isInternational = false,
    this.isAudio = false,
  });

  AppointmentItem toAppointmentItem() {
    return AppointmentItem(
      patientName: name,
      visitType: isInternational ? 'International' : 'Initial',
      mode: isAudio ? 'Audio' : 'Video',
      timeLabel: 'Today, ${timeAndMode.split('•').first.trim()}',
      status: AppointmentStatus.upcoming,
    );
  }
}

class HomeViewModel extends ViewModel {
  bool _isAcceptingInstantCalls = true;

  bool get isAcceptingInstantCalls => _isAcceptingInstantCalls;

  String get doctorName => 'Dr. Meera';
  String get dateLabel => 'Thursday, 24 December';
  int get totalAppointmentsToday => 8;
  int get upcomingAppointments => 5;
  int get completedAppointments => 3;
  int get bookingRequestsCount => 3;

  String get nextPatientName => 'Anjali';
  String get nextPatientMeta => '34 yrs • Female • India';
  String get nextConsultationTime => '10:30 AM IST';

  final List<UpcomingTodayItem> upcomingToday = const [
    UpcomingTodayItem(
      name: 'Rahul Menon',
      timeAndMode: '11:30 AM IST • Audio',
      tag: 'International',
      isInternational: true,
      isAudio: true,
    ),
    UpcomingTodayItem(
      name: 'Nisha Thomas',
      timeAndMode: '02:00 PM IST • Video',
      tag: 'Initial consultation • India',
      isInternational: false,
      isAudio: false,
    ),
  ];

  PatientItem get nextPatient => const PatientItem(
        id: 'ZM-1042',
        name: 'Anjali Pillai',
        age: 34,
        gender: 'Female',
        statusTag: 'Follow-up today',
        lastConsultation: '12 Dec 2026',
        showInitialsOnly: false,
      );

  AppointmentItem get nextAppointment => const AppointmentItem(
        patientName: 'Anjali Pillai',
        visitType: 'Follow-up',
        mode: 'Video',
        timeLabel: 'Today, 10:30 AM',
        status: AppointmentStatus.upcoming,
        canStartNow: true,
      );

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  void toggleInstantCalls(bool value) {
    _isAcceptingInstantCalls = value;
    notifyListeners();
  }
}
