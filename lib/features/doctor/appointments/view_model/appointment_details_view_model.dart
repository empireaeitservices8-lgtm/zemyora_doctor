import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/appointment_detail_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/repository/appointments_repository.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class AppointmentDetailsViewModel extends ViewModel {
  final AppointmentItem appointment;
  final AppointmentsRepository _repository;

  AppointmentDetailModel? _detail;
  StartConsultationResponseModel? _lastSession;
  String? _errorMessage;
  bool _isStartingConsultation = false;

  AppointmentDetailsViewModel({
    required this.appointment,
    AppointmentsRepository? repository,
  }) : _repository = repository ?? AppointmentsRepository() {
    if (appointment.id != null) {
      fetchAppointmentDetail();
    }
  }

  AppointmentDetailModel? get detail => _detail;
  StartConsultationResponseModel? get lastSession => _lastSession;
  String? get errorMessage => _errorMessage;
  bool get isStartingConsultation => _isStartingConsultation;

  String get bookingCode =>
      (_detail?.bookingCode.isNotEmpty == true)
          ? _detail!.bookingCode
          : appointment.bookingId;

  String get bookingSubtitle => 'Booking • $bookingCode';

  String get patientName =>
      (_detail?.patient?.fullName.isNotEmpty == true)
          ? _detail!.patient!.fullName
          : appointment.patientName;

  int get patientAge => _detail?.patient?.age ?? appointment.age;

  String get patientGender => _detail?.patient?.gender.isNotEmpty == true
      ? _formatGender(_detail!.patient!.gender)
      : appointment.gender;

  String get patientCountry => _detail?.patient?.country.isNotEmpty == true
      ? _formatCountry(_detail!.patient!.country)
      : appointment.country;

  String get flagEmoji => _detail?.patient?.country.isNotEmpty == true
      ? _countryFlag(_detail!.patient!.country)
      : appointment.flagEmoji;

  String get patientMeta {
    final parts = <String>[];
    if (patientAge > 0) parts.add('$patientAge yrs');
    if (patientGender.isNotEmpty) parts.add(patientGender);
    if (patientCountry.isNotEmpty) parts.add(patientCountry);
    return parts.join(' • ');
  }

  bool get isNewBooking => _detail?.isNewBooking ?? appointment.isNewBooking;

  String get mode => _detail != null
      ? (_detail!.mode.toUpperCase() == 'AUDIO' ? 'Audio' : 'Video')
      : appointment.mode;

  bool get isAudio => mode.toLowerCase() == 'audio';

  String get visitType => _detail != null
      ? _formatVisitType(_detail!.visitType)
      : appointment.visitType;

  String get scheduledTitle =>
      isAudio ? 'Scheduled audio call' : 'Scheduled video call';

  DateTime? get _parsedStart => _detail != null && _detail!.startAtUtc.isNotEmpty
      ? DateTime.tryParse(_detail!.startAtUtc)?.toLocal()
      : appointment.scheduledDate;

  DateTime? get _parsedEnd => _detail != null && _detail!.endAtUtc.isNotEmpty
      ? DateTime.tryParse(_detail!.endAtUtc)?.toLocal()
      : null;

  String get formattedFullDate {
    final start = _parsedStart;
    if (start != null) {
      return DateFormat('EEEE, d MMMM yyyy').format(start);
    }
    return '';
  }

  String get formattedTimeRange {
    final start = _parsedStart;
    final end = _parsedEnd;
    if (start != null && end != null) {
      final startTime = DateFormat('hh:mm').format(start);
      final endTime = DateFormat('hh:mm a').format(end);
      return '$startTime–$endTime IST';
    }
    if (start != null) {
      return '${DateFormat('hh:mm a').format(start)} IST';
    }
    return '${appointment.timeLabel} IST';
  }

  String get scheduleRange {
    final start = _parsedStart;
    if (start != null) {
      return '${DateFormat('d MMM').format(start)} • $formattedTimeRange';
    }
    return '${appointment.timeLabel} IST';
  }

  String get concernTitle => _detail?.concernTitle ?? '';
  String get concernNotes => _detail?.concernNotes ?? '';
  String get consultationInstructions => _detail?.consultationInstructions ?? '';

  Future<void> fetchAppointmentDetail() async {
    final id = appointment.id;
    if (id == null || isLoading) return;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getAppointmentDetail(
        appointmentId: id,
        onSuccess: (data) {
          _detail = data;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load appointment details.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<StartConsultationResponseModel?> startConsultation() async {
    if (_isStartingConsultation) return null;
    final id = _detail?.id ?? appointment.id;
    if (id == null) {
      showToast('Appointment ID is missing.', isError: true);
      return null;
    }

    _isStartingConsultation = true;
    notifyListeners();

    StartConsultationResponseModel? result;
    try {
      await _repository.startConsultation(
        appointmentId: id,
        request: StartConsultationRequestModel(
          mode: isAudio ? 'AUDIO' : 'VIDEO',
        ),
        onSuccess: (response) {
          _lastSession = response;
          result = response;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Consultation started.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to start consultation.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isStartingConsultation = false;
      notifyListeners();
    }
    return result;
  }

  PatientItem toPatientItem() {
    return PatientItem(
      id: _detail?.patient?.patientCode.isNotEmpty == true
          ? _detail!.patient!.patientCode
          : bookingCode,
      name: patientName,
      age: patientAge,
      gender: patientGender,
      statusTag: visitType,
      lastConsultation: formattedFullDate,
      showInitialsOnly: appointment.showInitialsOnly,
    );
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
