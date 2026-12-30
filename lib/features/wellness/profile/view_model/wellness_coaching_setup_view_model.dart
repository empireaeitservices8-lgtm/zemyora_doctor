import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_setup_model.dart';
import 'package:zemyora_doctor/features/wellness/register/repository/wellness_register_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessCoachingSetupViewModel extends ViewModel {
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

  static const List<String> bufferOptions = [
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

  final String phoneNumber;
  final bool isOnboarding;
  final WellnessRegisterRepository _repository;

  final TextEditingController individualFeeController =
      TextEditingController(text: '500');
  final TextEditingController groupFeeController =
      TextEditingController(text: '250');

  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  String _sessionDuration = '30 minutes';
  String _bufferDuration = '10 minutes';
  String _timeZone = timeZoneOptions.first;

  WellnessCoachingSetupViewModel({
    this.phoneNumber = '',
    this.isOnboarding = false,
    WellnessRegisterRepository? repository,
  }) : _repository = repository ?? WellnessRegisterRepository();

  List<bool> get selectedDays => List.unmodifiable(_selectedDays);
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get sessionDuration => _sessionDuration;
  String get bufferDuration => _bufferDuration;
  String get timeZone => _timeZone;

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourStr:$minStr $period';
  }

  String get formattedStartTime => _formatTime(_startTime);
  String get formattedEndTime => _formatTime(_endTime);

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

  void setSessionDuration(String value) {
    _sessionDuration = value;
    notifyListeners();
  }

  void setBufferDuration(String value) {
    _bufferDuration = value;
    notifyListeners();
  }

  void setTimeZone(String value) {
    _timeZone = value;
    notifyListeners();
  }

  List<String> get _selectedWorkingDayCodes {
    final codes = <String>[];
    for (var i = 0; i < _selectedDays.length; i++) {
      if (_selectedDays[i]) codes.add(dayApiCodes[i]);
    }
    return codes;
  }

  int get _parsedSlotDuration {
    final match = RegExp(r'\d+').firstMatch(_sessionDuration);
    return int.tryParse(match?.group(0) ?? '') ?? 30;
  }

  String get _apiTimeZone {
    final idx = _timeZone.indexOf('•');
    if (idx != -1 && idx + 1 < _timeZone.length) {
      return _timeZone.substring(idx + 1).trim();
    }
    return _timeZone.trim();
  }

  Future<void> saveSettings(BuildContext context) async {
    if (isLoading) return;

    final indFee = num.tryParse(individualFeeController.text.trim()) ?? 0;
    final grpFee = num.tryParse(groupFeeController.text.trim()) ?? 0;
    if (indFee <= 0 || grpFee <= 0) {
      showToast('Please enter valid session fees', isError: true);
      return;
    }
    final workingDays = _selectedWorkingDayCodes;
    if (workingDays.isEmpty) {
      showToast('Please select at least one working day', isError: true);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveCoachingSetup(
        includeToken: !isOnboarding,
        request: WellnessSetupRequestModel(
          phoneNumber: phoneNumber.isNotEmpty ? phoneNumber : null,
          individualFeeInr: indFee,
          groupFeeInr: grpFee,
          workingDays: workingDays,
          startTime: formattedStartTime,
          endTime: formattedEndTime,
          slotDurationMinutes: _parsedSlotDuration,
          timezone: _apiTimeZone,
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Coaching setup saved successfully.',
          );
          Navigator.pop(context, true);
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save coaching setup. Please try again.',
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
    individualFeeController.dispose();
    groupFeeController.dispose();
    super.dispose();
  }
}
