import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/doctor/home/model/home_dashboard_model.dart';
import 'package:zemyora_doctor/features/doctor/home/model/instant_calls_model.dart';
import 'package:zemyora_doctor/features/doctor/home/repository/home_repository.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class UpcomingTodayItem {
  final int? id;
  final String bookingCode;
  final String name;
  final String timeAndMode;
  final String timeOnly;
  final String tag;
  final bool isInternational;
  final bool isAudio;
  final String country;

  const UpcomingTodayItem({
    this.id,
    this.bookingCode = '',
    required this.name,
    required this.timeAndMode,
    required this.timeOnly,
    required this.tag,
    this.isInternational = false,
    this.isAudio = false,
    this.country = 'India',
  });

  AppointmentItem toAppointmentItem() {
    return AppointmentItem(
      id: id,
      bookingId: bookingCode.isNotEmpty ? bookingCode : 'ZM-1042',
      patientName: name,
      visitType: isInternational ? 'International' : 'Initial consultation',
      mode: isAudio ? 'Audio' : 'Video',
      timeLabel: timeOnly,
      country: country,
      status: AppointmentStatus.upcoming,
    );
  }
}

class HomeViewModel extends ViewModel {
  final HomeRepository _repository;

  HomeDashboardModel? _dashboard;
  bool _isAcceptingInstantCalls = false;
  String? _errorMessage;

  HomeViewModel({HomeRepository? repository})
      : _repository = repository ?? HomeRepository() {
    fetchDashboard();
  }

  HomeDashboardModel? get dashboard => _dashboard;
  bool get isAcceptingInstantCalls => _isAcceptingInstantCalls;
  String? get errorMessage => _errorMessage;
  bool get hasDashboardData => _dashboard != null;

  String get doctorName {
    final name = _dashboard?.doctor?.fullName.trim() ?? '';
    return name.isNotEmpty ? name : 'Doctor';
  }

  String? get doctorPhotoUrl {
    final url = _dashboard?.doctor?.profilePhotoUrl?.trim();
    if (url == null || url.isEmpty) return null;
    return url;
  }

  int get unreadNotificationsCount =>
      _dashboard?.doctor?.unreadNotificationsCount ?? 0;

  String get timezoneLabel =>
      _formatTimezone(_dashboard?.doctor?.timezone ?? 'Asia/Kolkata');

  String get dateLabel {
    final raw = _dashboard?.todaySummary?.date;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        return DateFormat('EEEE, d MMMM').format(parsed);
      }
    }
    return DateFormat('EEEE, d MMMM').format(DateTime.now());
  }

  int get totalAppointmentsToday => _dashboard?.todaySummary?.bookedCount ?? 0;
  int get upcomingAppointments => _dashboard?.todaySummary?.upcomingCount ?? 0;
  int get completedAppointments =>
      _dashboard?.todaySummary?.completedCount ?? 0;
  int get bookingRequestsCount => _dashboard?.newAppointmentsCount ?? 0;

  HomeNextConsultationModel? get nextConsultation =>
      _dashboard?.nextConsultation;
  bool get hasNextConsultation => _dashboard?.nextConsultation != null;

  String get nextPatientName =>
      _dashboard?.nextConsultation?.patient?.fullName ?? '';

  String get nextPatientMeta {
    final p = _dashboard?.nextConsultation?.patient;
    if (p == null) return '';
    final parts = <String>[];
    if (p.age > 0) parts.add('${p.age} yrs');
    if (p.gender.isNotEmpty) parts.add(_formatGender(p.gender));
    if (p.country.isNotEmpty) parts.add(_formatCountry(p.country));
    return parts.join(' • ');
  }

  String get nextConsultationTime {
    final raw = _dashboard?.nextConsultation?.startAtUtc ?? '';
    if (raw.isEmpty) return '';
    return '${_formatUtcTime(raw)} IST';
  }

  String get nextConsultationMode =>
      _formatMode(_dashboard?.nextConsultation?.mode ?? 'VIDEO');

  String get nextConsultationVisitType =>
      _formatVisitType(_dashboard?.nextConsultation?.visitType ?? 'FOLLOW_UP');

  List<UpcomingTodayItem> get upcomingToday {
    final list = _dashboard?.upcomingToday ?? [];
    return list.map((item) {
      final isAudio = item.mode.toUpperCase() == 'AUDIO';
      final modeLabel = _formatMode(item.mode);
      final timeOnly = _formatUtcTime(item.startAtUtc);
      final countryName = _formatCountry(item.country);
      final tag = item.isInternational
          ? 'International'
          : '${_formatVisitType(item.visitType)}${countryName.isNotEmpty ? ' • $countryName' : ''}';
      return UpcomingTodayItem(
        id: item.id,
        bookingCode: item.bookingCode,
        name: item.patientName,
        timeOnly: timeOnly,
        timeAndMode: '$timeOnly IST • $modeLabel',
        tag: tag,
        isInternational: item.isInternational,
        isAudio: isAudio,
        country: countryName.isNotEmpty ? countryName : 'India',
      );
    }).toList();
  }

  int get followUpsTotalThisWeek =>
      _dashboard?.followUpQueue?.totalThisWeek ?? 0;

  String get followUpsBreakdown {
    final booked = _dashboard?.followUpQueue?.bookedCount ?? 0;
    final awaiting = _dashboard?.followUpQueue?.awaitingBookingCount ?? 0;
    return '$booked booked • $awaiting awaiting booking';
  }

  String get availabilityHoursLabel {
    final av = _dashboard?.availability;
    if (av == null || av.startTime.isEmpty || av.endTime.isEmpty) {
      return 'Not configured yet';
    }
    final tzShort = av.timezone == 'Asia/Kolkata' ? 'IST' : av.timezone;
    return '${av.startTime} – ${av.endTime} $tzShort';
  }

  String get availabilityModesLabel {
    final av = _dashboard?.availability;
    if (av == null) {
      return 'Tap to set working hours and slot duration';
    }
    final modes = av.consultationModes.map(_formatMode).toList();
    final modeText = modes.length == 2
        ? '${modes[0]} & ${modes[1].toLowerCase()}'
        : modes.isNotEmpty
            ? modes.join(', ')
            : 'Video & audio';
    final duration = av.slotDurationMinutes > 0
        ? '${av.slotDurationMinutes} min slots'
        : '30 min slots';
    return '$modeText • $duration';
  }

  PatientItem get nextPatient {
    final nc = _dashboard?.nextConsultation;
    final p = nc?.patient;
    return PatientItem(
      id: p?.patientCode.isNotEmpty == true
          ? p!.patientCode
          : (nc?.bookingCode ?? 'ZM-1042'),
      name: p?.fullName ?? 'Patient',
      age: p?.age ?? 0,
      gender: _formatGender(p?.gender ?? ''),
      statusTag: nextConsultationVisitType,
      lastConsultation: dateLabel,
      showInitialsOnly: false,
    );
  }

  AppointmentItem get nextAppointment {
    final nc = _dashboard?.nextConsultation;
    final p = nc?.patient;
    return AppointmentItem(
      id: nc?.id,
      bookingId: nc?.bookingCode ?? 'ZM-1042',
      patientName: p?.fullName ?? 'Patient',
      visitType: nextConsultationVisitType,
      mode: nextConsultationMode,
      timeLabel: _formatUtcTime(nc?.startAtUtc ?? ''),
      country: _formatCountry(p?.country ?? 'IN'),
      age: p?.age ?? 0,
      gender: _formatGender(p?.gender ?? ''),
      status: AppointmentStatus.upcoming,
      canStartNow: true,
    );
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  Future<void> fetchDashboard() async {
    if (isLoading) return;
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getHomeDashboard(
        onSuccess: (data) {
          _dashboard = data;
          _isAcceptingInstantCalls =
              data.doctor?.acceptingInstantCalls ?? false;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load dashboard.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool _isUpdatingInstantCalls = false;

  Future<void> toggleInstantCalls(bool value) async {
    if (_isUpdatingInstantCalls) return;
    final previous = _isAcceptingInstantCalls;
    _isAcceptingInstantCalls = value;
    _isUpdatingInstantCalls = true;
    notifyListeners();

    try {
      await _repository.updateInstantCalls(
        request: InstantCallsRequestModel(acceptingInstantCalls: value),
        onSuccess: (response) {
          if (response.acceptingInstantCalls != null) {
            _isAcceptingInstantCalls = response.acceptingInstantCalls!;
          }
          showToast(
            response.message.isNotEmpty
                ? response.message
                : (_isAcceptingInstantCalls
                    ? 'Accepting instant calls enabled'
                    : 'Accepting instant calls paused'),
          );
        },
        onError: (error) {
          _isAcceptingInstantCalls = previous;
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to update instant call status',
            isError: true,
          );
        },
      );
    } catch (_) {
      _isAcceptingInstantCalls = previous;
    } finally {
      _isUpdatingInstantCalls = false;
      notifyListeners();
    }
  }

  static String _formatUtcTime(String utcIso) {
    if (utcIso.isEmpty) return '';
    final parsed = DateTime.tryParse(utcIso);
    if (parsed == null) return utcIso;
    return DateFormat('hh:mm a').format(parsed.toLocal());
  }

  static String _formatGender(String raw) {
    switch (raw.toUpperCase()) {
      case 'FEMALE':
        return 'Female';
      case 'MALE':
        return 'Male';
      case 'OTHER':
        return 'Other';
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

  static String _formatMode(String raw) {
    switch (raw.toUpperCase()) {
      case 'VIDEO':
        return 'Video';
      case 'AUDIO':
        return 'Audio';
      default:
        return raw;
    }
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

  static String _formatTimezone(String tz) {
    if (tz == 'Asia/Kolkata') return 'IST (UTC+05:30)';
    return tz;
  }
}
