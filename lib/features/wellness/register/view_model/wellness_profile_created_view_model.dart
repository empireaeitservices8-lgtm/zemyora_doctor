import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/register/view/verification_pending_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessProfileCreatedViewModel extends ViewModel {
  static const List<String> dayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> durationOptions = [
    '30 minutes',
    '45 minutes',
    '60 minutes',
  ];

  final String phoneNumber;

  final TextEditingController individualFeeController =
      TextEditingController(text: '600');
  final TextEditingController groupFeeController =
      TextEditingController(text: '350');

  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  String _slotDuration = '45 minutes';

  bool _isCoachingSetupDone = false;

  WellnessProfileCreatedViewModel({this.phoneNumber = ''});

  List<bool> get selectedDays => List.unmodifiable(_selectedDays);
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get slotDuration => _slotDuration;
  bool get isCoachingSetupDone => _isCoachingSetupDone;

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

  void setSlotDuration(String value) {
    _slotDuration = value;
    notifyListeners();
  }

  bool saveCoachingSetup() {
    final indFee = int.tryParse(individualFeeController.text.trim()) ?? 0;
    final grpFee = int.tryParse(groupFeeController.text.trim()) ?? 0;
    if (indFee <= 0 || grpFee <= 0) {
      showToast('Please enter valid session fees', isError: true);
      return false;
    }
    if (!_selectedDays.contains(true)) {
      showToast('Please select at least one available day', isError: true);
      return false;
    }
    _isCoachingSetupDone = true;
    showToast('Coaching setup saved.');
    notifyListeners();
    return true;
  }

  void markCoachingSetupDone() {
    _isCoachingSetupDone = true;
    notifyListeners();
  }

  void continueToPending(BuildContext context) {
    if (!_isCoachingSetupDone) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      VerificationPendingScreen.routeName,
      (route) => false,
      arguments: const VerificationPendingParams(
        isWellnessFlow: true,
        verificationStatus: 'PENDING',
      ),
    );
  }

  @override
  void dispose() {
    individualFeeController.dispose();
    groupFeeController.dispose();
    super.dispose();
  }
}
