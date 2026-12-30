import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/register/view/verification_pending_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_fees_availability_model.dart';
import 'package:zemyora_doctor/features/yoga/register/repository/yoga_register_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaProfileCreatedViewModel extends ViewModel {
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
  static const List<String> dayShortNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> classDurationOptions = [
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

  final String phoneNumber;
  final String timezone;
  final YogaRegisterRepository _repository;

  final TextEditingController groupFeeController =
      TextEditingController(text: '350');
  final TextEditingController individualFeeController =
      TextEditingController(text: '700');

  bool _feesSaved = false;
  bool _availabilitySaved = false;

  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 19, minute: 0);
  String _classDuration = '45 minutes';
  String _bufferBetweenClasses = '15 minutes';
  bool _groupEnabled = true;
  bool _individualEnabled = true;

  YogaProfileCreatedViewModel({
    this.phoneNumber = '',
    this.timezone = 'IST (UTC+05:30)',
    YogaRegisterRepository? repository,
  }) : _repository = repository ?? YogaRegisterRepository();

  bool get feesSaved => _feesSaved;
  bool get availabilitySaved => _availabilitySaved;
  bool get isSetupComplete => _feesSaved && _availabilitySaved;

  List<bool> get selectedDays => List.unmodifiable(_selectedDays);
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get classDuration => _classDuration;
  String get bufferBetweenClasses => _bufferBetweenClasses;
  bool get groupEnabled => _groupEnabled;
  bool get individualEnabled => _individualEnabled;

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourStr:$minStr $period';
  }

  String _formatTime24(TimeOfDay time) {
    final hourStr = time.hour.toString().padLeft(2, '0');
    final minStr = time.minute.toString().padLeft(2, '0');
    return '$hourStr:$minStr';
  }

  int _parseMinutes(String label, int fallback) {
    final match = RegExp(r'\d+').firstMatch(label);
    return match != null ? int.tryParse(match.group(0)!) ?? fallback : fallback;
  }

  String get formattedStartTime => formatTime(_startTime);
  String get formattedEndTime => formatTime(_endTime);

  String get feesSubtitle => _feesSaved
      ? 'Group: ₹${groupFeeController.text.trim()} • Individual: ₹${individualFeeController.text.trim()}'
      : 'Set group and individual class fees';

  String get availabilitySubtitle {
    if (!_availabilitySaved) {
      return 'Choose your teaching days and hours';
    }
    return '${_formatDaysSummary()} • $formattedStartTime – $formattedEndTime';
  }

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

  void setBufferBetweenClasses(String value) {
    _bufferBetweenClasses = value;
    notifyListeners();
  }

  void toggleGroupFormat() {
    _groupEnabled = !_groupEnabled;
    notifyListeners();
  }

  void toggleIndividualFormat() {
    _individualEnabled = !_individualEnabled;
    notifyListeners();
  }

  Future<void> saveFees(BuildContext context) async {
    if (isLoading) return;

    final groupFee = int.tryParse(groupFeeController.text.trim()) ?? 0;
    final individualFee =
        int.tryParse(individualFeeController.text.trim()) ?? 0;
    if (groupFee <= 0 && individualFee <= 0) {
      showToast('Please enter valid class fees', isError: true);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveYogaFees(
        request: YogaFeesRequestModel(
          phoneNumber: phoneNumber,
          groupFeeInr: groupFee,
          individualFeeInr: individualFee,
          groupFeeUsd: (groupFee / 50).round(),
          individualFeeUsd: (individualFee / 50).round(),
        ),
        onSuccess: (response) {
          _feesSaved = true;
          if (response.groupFeeInr != null) {
            groupFeeController.text = response.groupFeeInr.toString();
          }
          if (response.individualFeeInr != null) {
            individualFeeController.text = response.individualFeeInr.toString();
          }
          notifyListeners();
          if (!context.mounted) return;
          Navigator.pop(context);
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Class fees saved successfully.',
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save class fees.',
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

  Future<void> saveAvailability(BuildContext context) async {
    if (isLoading) return;

    final workingDays = <String>[];
    for (int i = 0; i < _selectedDays.length; i++) {
      if (_selectedDays[i]) workingDays.add(dayApiCodes[i]);
    }
    if (workingDays.isEmpty) {
      showToast('Please select at least one working day', isError: true);
      return;
    }
    if (!_groupEnabled && !_individualEnabled) {
      showToast('Please select at least one class format', isError: true);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveYogaAvailability(
        request: YogaAvailabilityRequestModel(
          phoneNumber: phoneNumber,
          workingDays: workingDays,
          startTime: _formatTime24(_startTime),
          endTime: _formatTime24(_endTime),
          slotDurationMinutes: _parseMinutes(_classDuration, 45),
          bufferMinutes: _parseMinutes(_bufferBetweenClasses, 15),
          timezone: timezone,
        ),
        onSuccess: (response) {
          _availabilitySaved = true;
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

  void onContinue(BuildContext context) {
    if (!isSetupComplete) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      VerificationPendingScreen.routeName,
      (route) => false,
      arguments: const VerificationPendingParams(
        message:
            'Your instructor profile and teaching credentials have been submitted and are under review.',
        verificationStatus: 'PENDING',
        isYogaFlow: true,
      ),
    );
  }

  @override
  void dispose() {
    groupFeeController.dispose();
    individualFeeController.dispose();
    super.dispose();
  }
}
