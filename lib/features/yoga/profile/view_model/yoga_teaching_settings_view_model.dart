import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/profile/repository/yoga_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaTeachingSettingsViewModel extends ViewModel {
  static const List<String> dayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> dayApiCodes = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  static const List<String> durationOptions = [
    '30 minutes',
    '45 minutes',
    '60 minutes',
    '75 minutes',
    '90 minutes',
  ];

  static const List<String> breakOptions = [
    '0 minutes',
    '5 minutes',
    '10 minutes',
    '15 minutes',
    '20 minutes',
  ];

  static const List<String> timeZoneOptions = [
    'India • IST (UTC+05:30)',
    'UAE • GST (UTC+04:00)',
    'UK • GMT (UTC+00:00)',
    'Singapore • SGT (UTC+08:00)',
  ];

  final YogaProfileRepository _repository;

  final TextEditingController groupFeeController = TextEditingController();
  final TextEditingController individualFeeController = TextEditingController();

  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 19, minute: 0);
  String _classDuration = '45 minutes';
  String _breakDuration = '15 minutes';
  String _timeZone = timeZoneOptions.first;
  num _groupFeeUsd = 0;
  num _individualFeeUsd = 0;
  bool _isFetching = false;

  YogaTeachingSettingsViewModel({YogaProfileRepository? repository})
      : _repository = repository ?? YogaProfileRepository();

  List<bool> get selectedDays => List.unmodifiable(_selectedDays);
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get classDuration => _classDuration;
  String get breakDuration => _breakDuration;
  String get timeZone => _timeZone;
  bool get isFetching => _isFetching;

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourStr:$minStr $period';
  }

  TimeOfDay? _parseTime(String raw) {
    final trimmed = raw.trim().toUpperCase();
    if (trimmed.isEmpty) return null;

    final match12 = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(trimmed);
    if (match12 != null) {
      var hour = int.tryParse(match12.group(1)!) ?? 0;
      final minute = int.tryParse(match12.group(2)!) ?? 0;
      final period = match12.group(3)!;
      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
      return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
    }

    final match24 = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(trimmed);
    if (match24 != null) {
      final hour = int.tryParse(match24.group(1)!) ?? 0;
      final minute = int.tryParse(match24.group(2)!) ?? 0;
      return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
    }
    return null;
  }

  int _parseMinutes(String raw, int fallback) {
    final match = RegExp(r'\d+').firstMatch(raw);
    return int.tryParse(match?.group(0) ?? '') ?? fallback;
  }

  String _formatFeeNum(num value) {
    if (value <= 0) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  String get formattedStartTime => _formatTime(_startTime);
  String get formattedEndTime => _formatTime(_endTime);

  Future<void> fetchSettings() async {
    _isFetching = true;
    notifyListeners();

    try {
      await _repository.getTeachingSettings(
        onSuccess: (response) {
          groupFeeController.text = _formatFeeNum(response.groupFeeInr);
          individualFeeController.text =
              _formatFeeNum(response.individualFeeInr);
          _groupFeeUsd = response.groupFeeUsd;
          _individualFeeUsd = response.individualFeeUsd;

          if (response.workingDays.isNotEmpty) {
            for (int i = 0; i < dayApiCodes.length; i++) {
              _selectedDays[i] = response.workingDays.contains(dayApiCodes[i]);
            }
          }

          final parsedStart = _parseTime(response.startTime);
          if (parsedStart != null) _startTime = parsedStart;
          final parsedEnd = _parseTime(response.endTime);
          if (parsedEnd != null) _endTime = parsedEnd;

          if (response.slotDurationMinutes > 0) {
            _classDuration = '${response.slotDurationMinutes} minutes';
          }
          if (response.bufferMinutes >= 0) {
            _breakDuration = '${response.bufferMinutes} minutes';
          }
          if (response.timezone.isNotEmpty) {
            _timeZone = response.timezone;
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to load teaching settings.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to load teaching settings.', isError: true);
    } finally {
      _isFetching = false;
      notifyListeners();
    }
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

  void setClassDuration(String value) {
    _classDuration = value;
    notifyListeners();
  }

  void setBreakDuration(String value) {
    _breakDuration = value;
    notifyListeners();
  }

  void setTimeZone(String value) {
    _timeZone = value;
    notifyListeners();
  }

  Future<void> saveSettings(BuildContext context) async {
    if (isLoading) return;

    final groupFee = num.tryParse(groupFeeController.text.trim()) ?? 0;
    final individualFee =
        num.tryParse(individualFeeController.text.trim()) ?? 0;
    if (groupFee <= 0 || individualFee <= 0) {
      showToast('Please enter valid class fees', isError: true);
      return;
    }

    final workingDays = <String>[];
    for (int i = 0; i < dayApiCodes.length; i++) {
      if (_selectedDays[i]) workingDays.add(dayApiCodes[i]);
    }
    if (workingDays.isEmpty) {
      showToast('Please select at least one teaching day', isError: true);
      return;
    }

    isLoading = true;
    try {
      await _repository.saveTeachingSettings(
        groupFeeInr: groupFee,
        individualFeeInr: individualFee,
        groupFeeUsd: _groupFeeUsd,
        individualFeeUsd: _individualFeeUsd,
        workingDays: workingDays,
        startTime: formattedStartTime,
        endTime: formattedEndTime,
        slotDurationMinutes: _parseMinutes(_classDuration, 45),
        bufferMinutes: _parseMinutes(_breakDuration, 15),
        timezone: _timeZone,
        onSuccess: (response) {
          showToast(
            response.message ?? 'Teaching settings saved successfully.',
          );
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to save teaching settings.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to save teaching settings.', isError: true);
    } finally {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    groupFeeController.dispose();
    individualFeeController.dispose();
    super.dispose();
  }
}
