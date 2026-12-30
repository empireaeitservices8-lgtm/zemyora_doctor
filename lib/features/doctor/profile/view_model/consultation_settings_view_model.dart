import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/home/model/instant_calls_model.dart';
import 'package:zemyora_doctor/features/doctor/home/repository/home_repository.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/consultation_settings_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/repository/profile_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/model/doctor_availability_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/doctor_fees_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class ConsultationSettingsViewModel extends ViewModel {
  final RegisterRepository _repository;
  final HomeRepository _homeRepository;
  final ProfileRepository _profileRepository;

  ConsultationSettingsViewModel({
    RegisterRepository? repository,
    HomeRepository? homeRepository,
    ProfileRepository? profileRepository,
  })  : _repository = repository ?? RegisterRepository(),
        _homeRepository = homeRepository ?? HomeRepository(),
        _profileRepository = profileRepository ?? ProfileRepository() {
    fetchSettings();
  }

  static const List<String> dayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> dayShortNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> dayApiCodes = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  final TextEditingController videoFeeController = TextEditingController();
  final TextEditingController audioFeeController = TextEditingController();

  bool _acceptingInstantCalls = false;
  bool _videoEnabled = true;
  bool _audioEnabled = true;
  bool _isLoadingSettings = false;
  bool _isUpdatingInstantCalls = false;

  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  String _slotDuration = '30 minutes';
  String _bufferBetweenCalls = '10 minutes';
  String _currency = 'INR';
  String _timezone = 'Asia/Kolkata';

  bool get acceptingInstantCalls => _acceptingInstantCalls;
  bool get videoEnabled => _videoEnabled;
  bool get audioEnabled => _audioEnabled;
  bool get isLoadingSettings => _isLoadingSettings;
  List<bool> get selectedDays => List.unmodifiable(_selectedDays);
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get slotDuration => _slotDuration;
  String get bufferBetweenCalls => _bufferBetweenCalls;

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourStr:$minStr $period';
  }

  String get formattedStartTime => formatTime(_startTime);
  String get formattedEndTime => formatTime(_endTime);

  String get feesSummary {
    final v = videoFeeController.text.trim();
    final a = audioFeeController.text.trim();
    if (v.isEmpty && a.isEmpty) return 'Tap to set consultation fees';
    return 'Video: ₹$v • Audio: ₹$a';
  }

  String get availabilitySummary =>
      '${_formatDaysSummary()} • $formattedStartTime – $formattedEndTime';

  String get timezoneSummary => _timezone == 'Asia/Kolkata'
      ? 'India • IST (UTC+05:30)'
      : _timezone;

  String _formatDaysSummary() {
    final activeIndices = <int>[];
    for (int i = 0; i < _selectedDays.length; i++) {
      if (_selectedDays[i]) activeIndices.add(i);
    }
    if (activeIndices.isEmpty) return 'No days';
    if (activeIndices.length == 7) return 'Every day';

    bool isConsecutive = true;
    for (int i = 1; i < activeIndices.length; i++) {
      if (activeIndices[i] != activeIndices[i - 1] + 1) {
        isConsecutive = false;
        break;
      }
    }
    if (isConsecutive && activeIndices.length > 1) {
      return '${dayShortNames[activeIndices.first]}–${dayShortNames[activeIndices.last]}';
    }
    return activeIndices.map((i) => dayShortNames[i]).join(', ');
  }

  List<String> get _activeWorkingDayCodes {
    final days = <String>[];
    for (int i = 0; i < _selectedDays.length; i++) {
      if (_selectedDays[i]) days.add(dayApiCodes[i]);
    }
    return days;
  }

  List<String> get _activeConsultationModes => <String>[
        if (_videoEnabled) 'VIDEO',
        if (_audioEnabled) 'AUDIO',
      ];

  TimeOfDay? _parseTimeOfDay(String raw) {
    final match =
        RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false)
            .firstMatch(raw.trim());
    if (match == null) return null;
    var hour = int.tryParse(match.group(1)!) ?? 9;
    final minute = int.tryParse(match.group(2)!) ?? 0;
    final period = match.group(3)!.toUpperCase();
    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  void _applySettings(ConsultationSettingsModel data) {
    videoFeeController.text = data.videoFee > 0 ? data.videoFee.toString() : '';
    audioFeeController.text = data.audioFee > 0 ? data.audioFee.toString() : '';
    _currency = data.currency.isNotEmpty ? data.currency : 'INR';
    _acceptingInstantCalls = data.acceptingInstantCalls;
    _timezone = data.timezone.isNotEmpty ? data.timezone : 'Asia/Kolkata';

    if (data.workingDays.isNotEmpty) {
      final upper = data.workingDays.map((e) => e.toUpperCase()).toSet();
      for (int i = 0; i < dayApiCodes.length; i++) {
        _selectedDays[i] = upper.contains(dayApiCodes[i]);
      }
    }

    final parsedStart = _parseTimeOfDay(data.startTime);
    if (parsedStart != null) _startTime = parsedStart;
    final parsedEnd = _parseTimeOfDay(data.endTime);
    if (parsedEnd != null) _endTime = parsedEnd;

    if (data.consultationModes.isNotEmpty) {
      final upperModes =
          data.consultationModes.map((e) => e.toUpperCase()).toSet();
      _videoEnabled = upperModes.contains('VIDEO');
      _audioEnabled = upperModes.contains('AUDIO');
    }
  }

  Future<void> fetchSettings() async {
    if (_isLoadingSettings) return;
    _isLoadingSettings = true;
    notifyListeners();

    try {
      await _profileRepository.getConsultationSettings(
        onSuccess: (data) {
          _applySettings(data);
        },
        onError: (_) {
          // Keep current state if fetch fails
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingSettings = false;
      notifyListeners();
    }
  }

  Future<void> toggleInstantCalls(bool value) async {
    if (_isUpdatingInstantCalls) return;
    final previous = _acceptingInstantCalls;
    _acceptingInstantCalls = value;
    _isUpdatingInstantCalls = true;
    notifyListeners();

    try {
      await _homeRepository.updateInstantCalls(
        request: InstantCallsRequestModel(acceptingInstantCalls: value),
        onSuccess: (response) {
          if (response.acceptingInstantCalls != null) {
            _acceptingInstantCalls = response.acceptingInstantCalls!;
          }
        },
        onError: (_) {
          _acceptingInstantCalls = previous;
        },
      );
    } catch (_) {
      _acceptingInstantCalls = previous;
    } finally {
      _isUpdatingInstantCalls = false;
      notifyListeners();
    }
  }

  void toggleVideo() {
    _videoEnabled = !_videoEnabled;
    notifyListeners();
  }

  void toggleAudio() {
    _audioEnabled = !_audioEnabled;
    notifyListeners();
  }

  void toggleDay(int index) {
    _selectedDays[index] = !_selectedDays[index];
    notifyListeners();
  }

  void setStartTime(TimeOfDay time) {
    _startTime = time;
    notifyListeners();
  }

  void setEndTime(TimeOfDay time) {
    _endTime = time;
    notifyListeners();
  }

  void setSlotDuration(String val) {
    _slotDuration = val;
    notifyListeners();
  }

  void setBufferBetweenCalls(String val) {
    _bufferBetweenCalls = val;
    notifyListeners();
  }

  Future<void> saveFees(BuildContext context) async {
    if (isLoading) return;

    final videoFee = int.tryParse(videoFeeController.text.trim()) ?? 0;
    final audioFee = int.tryParse(audioFeeController.text.trim()) ?? 0;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveDoctorFees(
        request: DoctorFeesRequestModel(
          videoFee: videoFee,
          audioFee: audioFee,
          currency: _currency,
        ),
        onSuccess: (response) {
          if (response.videoFee != null) {
            videoFeeController.text = response.videoFee.toString();
          }
          if (response.audioFee != null) {
            audioFeeController.text = response.audioFee.toString();
          }
          notifyListeners();
          if (!context.mounted) return;
          Navigator.pop(context);
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Consultation fees saved successfully.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save consultation fees.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  int _parseMinutes(String label, int fallback) {
    final match = RegExp(r'\d+').firstMatch(label);
    return match != null ? int.tryParse(match.group(0)!) ?? fallback : fallback;
  }

  Future<void> saveAvailability(BuildContext context) async {
    if (isLoading) return;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveDoctorAvailability(
        request: DoctorAvailabilityRequestModel(
          workingDays: _activeWorkingDayCodes,
          startTime: formattedStartTime,
          endTime: formattedEndTime,
          slotDurationMinutes: _parseMinutes(_slotDuration, 30),
          bufferMinutes: _parseMinutes(_bufferBetweenCalls, 10),
          consultationModes: _activeConsultationModes,
          timezone: _timezone,
        ),
        onSuccess: (response) {
          notifyListeners();
          if (!context.mounted) return;
          Navigator.pop(context);
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Availability saved successfully.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save availability.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> savePreferences(BuildContext context) async {
    if (isLoading) return;

    final videoFee = int.tryParse(videoFeeController.text.trim()) ?? 0;
    final audioFee = int.tryParse(audioFeeController.text.trim()) ?? 0;

    isLoading = true;
    notifyListeners();

    try {
      await _profileRepository.saveConsultationSettings(
        request: ConsultationSettingsModel(
          videoFee: videoFee,
          audioFee: audioFee,
          currency: _currency,
          workingDays: _activeWorkingDayCodes,
          startTime: formattedStartTime,
          endTime: formattedEndTime,
          acceptingInstantCalls: _acceptingInstantCalls,
          consultationModes: _activeConsultationModes,
          timezone: _timezone,
        ),
        onSuccess: (response) {
          _applySettings(response);
          notifyListeners();
          if (!context.mounted) return;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Consultation preferences saved successfully.',
          );
          Navigator.pop(context);
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save consultation preferences.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    videoFeeController.dispose();
    audioFeeController.dispose();
    super.dispose();
  }
}
