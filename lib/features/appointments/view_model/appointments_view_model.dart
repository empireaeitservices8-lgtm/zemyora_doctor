import 'package:zemyora_doctor/providers/view_model.dart';

enum AppointmentStatus { upcoming, completed, cancelled }

class AppointmentItem {
  final String bookingId;
  final String patientName;
  final String visitType;
  final String mode;
  final String timeLabel;
  final String country;
  final String flagEmoji;
  final int age;
  final String gender;
  final AppointmentStatus status;
  final bool canStartNow;
  final bool showInitialsOnly;
  final String? cancellationReason;

  const AppointmentItem({
    this.bookingId = 'ZM-3020',
    required this.patientName,
    required this.visitType,
    required this.mode,
    required this.timeLabel,
    this.country = 'India',
    this.flagEmoji = '🇮🇳',
    this.age = 34,
    this.gender = 'Female',
    required this.status,
    this.canStartNow = false,
    this.showInitialsOnly = false,
    this.cancellationReason,
  });

  String get initials {
    final parts = patientName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.substring(0, 1).toUpperCase();
  }

  String get queueSubtitle {
    if (visitType == 'International') {
      return '$timeLabel • International • $mode';
    }
    return '$timeLabel • $mode • $visitType';
  }

  String get statusLabel => switch (status) {
        AppointmentStatus.upcoming => 'Upcoming',
        AppointmentStatus.completed => 'Completed',
        AppointmentStatus.cancelled => 'Cancelled',
      };
}

class AppointmentsViewModel extends ViewModel {
  AppointmentStatus _selectedTab = AppointmentStatus.upcoming;

  final List<AppointmentItem> _allAppointments = const [
    // Upcoming
    AppointmentItem(
      bookingId: 'ZM-3020',
      patientName: 'Anjali Pillai',
      visitType: 'Follow-up',
      mode: 'Video',
      timeLabel: '10:30 AM',
      country: 'India',
      flagEmoji: '🇮🇳',
      age: 34,
      gender: 'Female',
      status: AppointmentStatus.upcoming,
      canStartNow: true,
    ),
    AppointmentItem(
      bookingId: 'ZM-3021',
      patientName: 'Rahul Menon',
      visitType: 'International',
      mode: 'Audio',
      timeLabel: '11:30 AM',
      country: 'UAE',
      flagEmoji: '🇦🇪',
      age: 41,
      gender: 'Male',
      status: AppointmentStatus.upcoming,
    ),
    AppointmentItem(
      bookingId: 'ZM-3022',
      patientName: 'Nisha Thomas',
      visitType: 'Initial',
      mode: 'Video',
      timeLabel: '02:00 PM',
      country: 'India',
      flagEmoji: '🇮🇳',
      age: 29,
      gender: 'Female',
      status: AppointmentStatus.upcoming,
    ),
    // Completed
    AppointmentItem(
      bookingId: 'ZM-3015',
      patientName: 'Ravi Kumar',
      visitType: 'Initial',
      mode: 'Video',
      timeLabel: '09:00 AM',
      age: 36,
      gender: 'Male',
      status: AppointmentStatus.completed,
      showInitialsOnly: true,
    ),
    AppointmentItem(
      bookingId: 'ZM-3012',
      patientName: 'Neha Joseph',
      visitType: 'Follow-up',
      mode: 'Video',
      timeLabel: '22 Dec, 04:00 PM',
      age: 35,
      gender: 'Female',
      status: AppointmentStatus.completed,
      showInitialsOnly: true,
    ),
    AppointmentItem(
      bookingId: 'ZM-3010',
      patientName: 'Arun Nair',
      visitType: 'Initial',
      mode: 'Audio',
      timeLabel: '22 Dec, 11:00 AM',
      age: 48,
      gender: 'Male',
      status: AppointmentStatus.completed,
      showInitialsOnly: true,
    ),
    // Cancelled
    AppointmentItem(
      bookingId: 'ZM-3008',
      patientName: 'Devika Nair',
      visitType: 'Initial',
      mode: 'Video',
      timeLabel: '22 Dec, 10:00 AM',
      age: 31,
      gender: 'Female',
      status: AppointmentStatus.cancelled,
      showInitialsOnly: true,
      cancellationReason: 'Patient requested to reschedule due to travel.',
    ),
    AppointmentItem(
      bookingId: 'ZM-3005',
      patientName: 'Sanjay Rao',
      visitType: 'Follow-up',
      mode: 'Audio',
      timeLabel: '20 Dec, 02:30 PM',
      age: 44,
      gender: 'Male',
      status: AppointmentStatus.cancelled,
      showInitialsOnly: true,
      cancellationReason: 'Cancelled by patient 2 hours before appointment.',
    ),
  ];

  AppointmentStatus get selectedTab => _selectedTab;

  List<AppointmentItem> get filteredAppointments =>
      _allAppointments.where((a) => a.status == _selectedTab).toList();

  void setTab(AppointmentStatus status) {
    if (_selectedTab == status) return;
    _selectedTab = status;
    notifyListeners();
  }
}
