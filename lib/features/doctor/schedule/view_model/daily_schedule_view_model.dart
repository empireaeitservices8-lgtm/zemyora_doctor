import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/schedule/model/schedule_slot_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum ScheduleViewMode { day, week }

class DailyScheduleViewModel extends ViewModel {
  ScheduleViewMode _viewMode = ScheduleViewMode.day;
  late int _selectedDayIndex;
  late final String monthTitle;
  late final List<ScheduleDayItem> days;

  static const List<String> _weekdayInitials = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  DailyScheduleViewModel() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diffFromMonday = today.weekday - DateTime.monday;
    final monday = today.subtract(Duration(days: diffFromMonday));
    _selectedDayIndex = diffFromMonday.clamp(0, 6);
    monthTitle = DateFormat('MMMM yyyy').format(today);
    days = List.generate(7, (i) {
      final date = monday.add(Duration(days: i));
      return ScheduleDayItem(
        weekdayInitial: _weekdayInitials[i],
        dayNumber: date.day,
        fullDateLabel: DateFormat('EEEE, d MMMM').format(date),
        slots: const [],
      );
    });
  }

  ScheduleViewMode get viewMode => _viewMode;
  int get selectedDayIndex => _selectedDayIndex;
  ScheduleDayItem get selectedDay => days[_selectedDayIndex];

  final List<String> weeklyHours = const [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
  ];

  final List<List<ScheduleSlotType?>> weeklyMatrix = List.generate(
    6,
    (_) => List<ScheduleSlotType?>.filled(7, null),
  );

  void setViewMode(ScheduleViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void selectDay(int index) {
    if (index < 0 || index >= days.length) return;
    _selectedDayIndex = index;
    notifyListeners();
  }

  void previousDay() {
    if (_selectedDayIndex > 0) {
      _selectedDayIndex--;
      notifyListeners();
    }
  }

  void nextDay() {
    if (_selectedDayIndex < days.length - 1) {
      _selectedDayIndex++;
      notifyListeners();
    }
  }
}
