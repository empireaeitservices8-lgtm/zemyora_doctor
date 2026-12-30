import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/schedule_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/repository/appointments_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum AppointmentStatus { upcoming, completed, cancelled }

enum ScheduleTabFilter { upcoming, newBooking, completed }

class AppointmentItem {
  final int? id;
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
  final DateTime? scheduledDate;
  final bool isUpNext;
  final bool isNewBooking;
  final bool checkEligibility;

  const AppointmentItem({
    this.id,
    this.bookingId = '',
    required this.patientName,
    required this.visitType,
    required this.mode,
    required this.timeLabel,
    this.country = '',
    this.flagEmoji = '🇮🇳',
    this.age = 0,
    this.gender = '',
    required this.status,
    this.canStartNow = false,
    this.showInitialsOnly = false,
    this.cancellationReason,
    this.scheduledDate,
    this.isUpNext = false,
    this.isNewBooking = false,
    this.checkEligibility = false,
  });

  String get initials {
    final parts = patientName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first.substring(0, 1).toUpperCase() : '?';
  }

  String get queueSubtitle {
    if (visitType == 'International') {
      return '$timeLabel • International • $mode';
    }
    return '$timeLabel • $mode • $visitType';
  }

  String get scheduleTimeAndMode => '$timeLabel IST • $mode';

  String get statusLabel => switch (status) {
        AppointmentStatus.upcoming => 'Upcoming',
        AppointmentStatus.completed => 'Completed',
        AppointmentStatus.cancelled => 'Cancelled',
      };
}

class AppointmentsViewModel extends ViewModel {
  final AppointmentsRepository _repository;

  late DateTime _selectedDate;
  late DateTime _weekStartDate;
  ScheduleTabFilter _selectedFilter = ScheduleTabFilter.upcoming;

  ScheduleCountsModel _counts =
      const ScheduleCountsModel(upcoming: 0, newCount: 0, completed: 0);
  Map<String, ScheduleCalendarDotModel> _calendarDots = {};
  List<AppointmentItem> _appointments = [];
  String _timezone = 'Asia/Kolkata';
  String? _errorMessage;

  static const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  AppointmentsViewModel({AppointmentsRepository? repository})
      : _repository = repository ?? AppointmentsRepository() {
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    final diffFromMonday = _selectedDate.weekday - DateTime.monday;
    _weekStartDate = _selectedDate.subtract(Duration(days: diffFromMonday));
  }

  DateTime get selectedDate => _selectedDate;
  ScheduleTabFilter get selectedFilter => _selectedFilter;
  String? get errorMessage => _errorMessage;

  String get timezoneLabel =>
      _timezone == 'Asia/Kolkata' ? 'IST (UTC+05:30)' : _timezone;

  String get sectionTitle => switch (_selectedFilter) {
        ScheduleTabFilter.upcoming => 'Day appointments',
        ScheduleTabFilter.newBooking => 'New bookings',
        ScheduleTabFilter.completed => 'Completed appointments',
      };

  String get formattedSelectedDate =>
      DateFormat('EEEE, d MMMM').format(_selectedDate);

  String get monthYearLabel => DateFormat('MMMM yyyy')
      .format(_weekStartDate.add(const Duration(days: 3)));

  List<DateTime> get weekDates => List.generate(
        7,
        (index) => _weekStartDate.add(Duration(days: index)),
      );

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatApiDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  String get _tabApiValue => switch (_selectedFilter) {
        ScheduleTabFilter.upcoming => 'upcoming',
        ScheduleTabFilter.newBooking => 'new',
        ScheduleTabFilter.completed => 'completed',
      };

  bool hasNewBookingOnDate(DateTime date) {
    final dot = _calendarDots[_formatApiDate(date)];
    return dot?.hasNewBooking ?? false;
  }

  bool hasBookedOnDate(DateTime date) {
    final dot = _calendarDots[_formatApiDate(date)];
    return dot?.hasBooked ?? false;
  }

  int get upcomingCount => _counts.upcoming;
  int get newCount => _counts.newCount;
  int get completedCount => _counts.completed;

  List<AppointmentItem> get filteredAppointments => _appointments;

  Future<void> fetchSchedule() async {
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getSchedule(
        date: _formatApiDate(_selectedDate),
        tab: _tabApiValue,
        onSuccess: (response) {
          _counts = response.counts;
          _timezone = response.timezone;
          _calendarDots = Map<String, ScheduleCalendarDotModel>.from(
            response.calendarDots,
          );
          _appointments = response.appointments
              .map((item) => _mapToAppointmentItem(item))
              .toList();
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load schedule.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  AppointmentItem _mapToAppointmentItem(ScheduleAppointmentModel item) {
    final parsedStart = DateTime.tryParse(item.startAtUtc)?.toLocal();
    final timeStr =
        parsedStart != null ? DateFormat('hh:mm a').format(parsedStart) : '';

    final modeLabel =
        item.mode.toUpperCase() == 'AUDIO' ? 'Audio' : 'Video';
    final visitLabel = item.isInternational
        ? 'International'
        : _formatVisitType(item.visitType);

    final statusEnum = switch (item.status.toUpperCase()) {
      'COMPLETED' => AppointmentStatus.completed,
      'CANCELLED' => AppointmentStatus.cancelled,
      _ => AppointmentStatus.upcoming,
    };

    return AppointmentItem(
      id: item.id,
      bookingId: item.bookingCode.isNotEmpty ? item.bookingCode : 'ZM-1042',
      patientName: item.patientName,
      visitType: visitLabel,
      mode: modeLabel,
      timeLabel: timeStr,
      country: _formatCountry(item.country),
      flagEmoji: _countryFlag(item.country),
      status: statusEnum,
      scheduledDate: parsedStart ?? _selectedDate,
      isUpNext: item.isUpNext,
      isNewBooking: item.isNewBooking,
      checkEligibility: item.isInternational,
      showInitialsOnly: true,
    );
  }

  void selectDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    final diffFromMonday = _selectedDate.weekday - DateTime.monday;
    _weekStartDate = _selectedDate.subtract(Duration(days: diffFromMonday));
    notifyListeners();
    fetchSchedule();
  }

  void previousWeek() {
    _weekStartDate = _weekStartDate.subtract(const Duration(days: 7));
    notifyListeners();
  }

  void nextWeek() {
    _weekStartDate = _weekStartDate.add(const Duration(days: 7));
    notifyListeners();
  }

  void setFilter(ScheduleTabFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
    fetchSchedule();
  }

  static String _formatVisitType(String raw) {
    switch (raw.toUpperCase()) {
      case 'FOLLOW_UP':
        return 'Follow-up';
      case 'INITIAL':
        return 'Initial consultation';
      default:
        return raw;
    }
  }

  static String _formatCountry(String code) {
    switch (code.toUpperCase()) {
      case 'IN':
        return 'India';
      case 'US':
        return 'United States';
      case 'AE':
        return 'UAE';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'SG':
        return 'Singapore';
      case 'AU':
        return 'Australia';
      default:
        return code;
    }
  }

  static String _countryFlag(String code) {
    switch (code.toUpperCase()) {
      case 'IN':
        return '🇮🇳';
      case 'US':
        return '🇺🇸';
      case 'AE':
        return '🇦🇪';
      case 'GB':
      case 'UK':
        return '🇬🇧';
      case 'SG':
        return '🇸🇬';
      case 'AU':
        return '🇦🇺';
      default:
        return '🌐';
    }
  }
}
