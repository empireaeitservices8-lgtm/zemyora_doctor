import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/model/doctor_availability_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/doctor_fees_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/view/verification_pending_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class ProfileCreatedViewModel extends ViewModel {
  final RegisterRepository _repository;
  final bool isApproved;
  final String? verificationStatus;
  final String? approvalMessage;

  ProfileCreatedViewModel({
    this.isApproved = false,
    this.verificationStatus,
    this.approvalMessage,
    RegisterRepository? repository,
  }) : _repository = repository ?? RegisterRepository();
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

  static const List<String> slotDurationOptions = [
    '15 minutes',
    '20 minutes',
    '30 minutes',
    '45 minutes',
    '60 minutes',
  ];

  static const List<String> bufferOptions = [
    '0 minutes',
    '5 minutes',
    '10 minutes',
    '15 minutes',
    '20 minutes',
  ];

  final TextEditingController videoFeeController =
      TextEditingController(text: '600');
  final TextEditingController audioFeeController =
      TextEditingController(text: '500');

  bool _feesSaved = false;
  bool _availabilitySaved = false;

  // Working days: Mon–Fri active by default (indices 0..4)
  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  String _slotDuration = '30 minutes';
  String _bufferBetweenCalls = '10 minutes';
  bool _videoEnabled = true;
  bool _audioEnabled = true;

  bool get feesSaved => _feesSaved;
  bool get availabilitySaved => _availabilitySaved;
  bool get isSetupComplete => _feesSaved && _availabilitySaved;

  List<bool> get selectedDays => List.unmodifiable(_selectedDays);
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get slotDuration => _slotDuration;
  String get bufferBetweenCalls => _bufferBetweenCalls;
  bool get videoEnabled => _videoEnabled;
  bool get audioEnabled => _audioEnabled;

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourStr:$minStr $period';
  }

  String get formattedStartTime => formatTime(_startTime);
  String get formattedEndTime => formatTime(_endTime);

  String get feesSubtitle => _feesSaved
      ? 'Video: ₹${videoFeeController.text.trim()} • Audio: ₹${audioFeeController.text.trim()}'
      : 'Set video and audio consultation charges';

  String get availabilitySubtitle {
    if (!_availabilitySaved) {
      return 'Choose your working hours and time slots';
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

    // Check if consecutive range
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

  void setSlotDuration(String value) {
    _slotDuration = value;
    notifyListeners();
  }

  void setBufferBetweenCalls(String value) {
    _bufferBetweenCalls = value;
    notifyListeners();
  }

  void toggleVideoMode() {
    _videoEnabled = !_videoEnabled;
    notifyListeners();
  }

  void toggleAudioMode() {
    _audioEnabled = !_audioEnabled;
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
          currency: 'INR',
        ),
        onSuccess: (response) {
          _feesSaved = true;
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

  static const List<String> dayApiCodes = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  int _parseMinutes(String label, int fallback) {
    final match = RegExp(r'\d+').firstMatch(label);
    return match != null ? int.tryParse(match.group(0)!) ?? fallback : fallback;
  }

  Future<void> saveAvailability(BuildContext context) async {
    if (isLoading) return;

    final workingDays = <String>[];
    for (int i = 0; i < _selectedDays.length; i++) {
      if (_selectedDays[i]) workingDays.add(dayApiCodes[i]);
    }
    final modes = <String>[
      if (_videoEnabled) 'VIDEO',
      if (_audioEnabled) 'AUDIO',
    ];

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveDoctorAvailability(
        request: DoctorAvailabilityRequestModel(
          workingDays: workingDays,
          startTime: formattedStartTime,
          endTime: formattedEndTime,
          slotDurationMinutes: _parseMinutes(_slotDuration, 30),
          bufferMinutes: _parseMinutes(_bufferBetweenCalls, 10),
          consultationModes: modes,
          timezone: 'Asia/Kolkata',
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

  void goToDashboard(BuildContext context) {
    final isPending = !isApproved ||
        (verificationStatus?.toUpperCase() == 'PENDING');
    if (isPending) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        VerificationPendingScreen.routeName,
        (route) => false,
        arguments: VerificationPendingParams(
          message: approvalMessage,
          verificationStatus: verificationStatus ?? 'PENDING',
        ),
      );
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      MainPageScreen.routeName,
      (route) => false,
    );
  }

  @override
  void dispose() {
    videoFeeController.dispose();
    audioFeeController.dispose();
    super.dispose();
  }
}
