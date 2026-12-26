import 'package:flutter/material.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class ConsultationSettingsViewModel extends ViewModel {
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

  final TextEditingController videoFeeController =
      TextEditingController(text: '600');
  final TextEditingController audioFeeController =
      TextEditingController(text: '500');

  bool _acceptingInstantCalls = true;
  bool _videoEnabled = true;
  bool _audioEnabled = true;

  final List<bool> _selectedDays = [true, true, true, true, true, false, false];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  String _slotDuration = '30 minutes';
  String _bufferBetweenCalls = '10 minutes';

  bool get acceptingInstantCalls => _acceptingInstantCalls;
  bool get videoEnabled => _videoEnabled;
  bool get audioEnabled => _audioEnabled;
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

  String get feesSummary =>
      'Video: ₹${videoFeeController.text.trim()} • Audio: ₹${audioFeeController.text.trim()}';

  String get availabilitySummary =>
      'Mon–Fri • $formattedStartTime – $formattedEndTime';

  String get timezoneSummary => 'India • IST (UTC+05:30)';

  void toggleInstantCalls(bool value) {
    _acceptingInstantCalls = value;
    notifyListeners();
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

  void saveFees(BuildContext context) {
    notifyListeners();
    Navigator.pop(context);
  }

  void saveAvailability(BuildContext context) {
    notifyListeners();
    Navigator.pop(context);
  }

  void savePreferences(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Consultation preferences saved')),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    videoFeeController.dispose();
    audioFeeController.dispose();
    super.dispose();
  }
}
