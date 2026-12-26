import 'package:zemyora_doctor/features/schedule/model/schedule_slot_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum ScheduleViewMode { day, week }

class DailyScheduleViewModel extends ViewModel {
  ScheduleViewMode _viewMode = ScheduleViewMode.day;
  int _selectedDayIndex = 3; // Thursday, 24 December
  final String monthTitle = 'December 2026';

  final List<ScheduleDayItem> days = const [
    ScheduleDayItem(
      weekdayInitial: 'M',
      dayNumber: 21,
      fullDateLabel: 'Monday, 21 December',
      slots: [
        ScheduleSlotModel(
          time: '09:00',
          title: 'Available',
          subtitle: 'Open • 30 min',
          type: ScheduleSlotType.available,
        ),
        ScheduleSlotModel(
          time: '10:00',
          title: 'Priya Das',
          subtitle: 'Video • Follow-up',
          type: ScheduleSlotType.followUp,
        ),
        ScheduleSlotModel(
          time: '12:30',
          title: 'Blocked',
          subtitle: 'Lunch break',
          type: ScheduleSlotType.blocked,
        ),
      ],
    ),
    ScheduleDayItem(
      weekdayInitial: 'T',
      dayNumber: 22,
      fullDateLabel: 'Tuesday, 22 December',
      slots: [
        ScheduleSlotModel(
          time: '09:30',
          title: 'Arun Nair',
          subtitle: 'Audio • Initial',
          type: ScheduleSlotType.booked,
        ),
        ScheduleSlotModel(
          time: '11:00',
          title: 'Neha Joseph',
          subtitle: 'Video • Follow-up',
          type: ScheduleSlotType.followUp,
        ),
        ScheduleSlotModel(
          time: '12:30',
          title: 'Blocked',
          subtitle: 'Lunch break',
          type: ScheduleSlotType.blocked,
        ),
      ],
    ),
    ScheduleDayItem(
      weekdayInitial: 'W',
      dayNumber: 23,
      fullDateLabel: 'Wednesday, 23 December',
      slots: [
        ScheduleSlotModel(
          time: '09:00',
          title: 'Ravi Kumar',
          subtitle: 'Video • Initial',
          type: ScheduleSlotType.booked,
        ),
        ScheduleSlotModel(
          time: '10:30',
          title: 'Available',
          subtitle: 'Open • 30 min',
          type: ScheduleSlotType.available,
        ),
        ScheduleSlotModel(
          time: '12:30',
          title: 'Blocked',
          subtitle: 'Lunch break',
          type: ScheduleSlotType.blocked,
        ),
      ],
    ),
    ScheduleDayItem(
      weekdayInitial: 'T',
      dayNumber: 24,
      fullDateLabel: 'Thursday, 24 December',
      slots: [
        ScheduleSlotModel(
          time: '09:00',
          title: 'Available',
          subtitle: 'Open • 30 min',
          type: ScheduleSlotType.available,
        ),
        ScheduleSlotModel(
          time: '10:30',
          title: 'Anjali Pillai',
          subtitle: 'Video • Follow-up',
          type: ScheduleSlotType.followUp,
        ),
        ScheduleSlotModel(
          time: '11:30',
          title: 'Rahul Menon',
          subtitle: 'Audio • Compliance review',
          type: ScheduleSlotType.followUp,
        ),
        ScheduleSlotModel(
          time: '12:30',
          title: 'Blocked',
          subtitle: 'Lunch break',
          type: ScheduleSlotType.blocked,
        ),
      ],
    ),
    ScheduleDayItem(
      weekdayInitial: 'F',
      dayNumber: 25,
      fullDateLabel: 'Friday, 25 December',
      slots: [
        ScheduleSlotModel(
          time: '09:00',
          title: 'Available',
          subtitle: 'Open • 30 min',
          type: ScheduleSlotType.available,
        ),
        ScheduleSlotModel(
          time: '11:00',
          title: 'Nisha Thomas',
          subtitle: 'Video • Initial',
          type: ScheduleSlotType.booked,
        ),
      ],
    ),
    ScheduleDayItem(
      weekdayInitial: 'S',
      dayNumber: 26,
      fullDateLabel: 'Saturday, 26 December',
      slots: [
        ScheduleSlotModel(
          time: '10:30',
          title: 'Nisha Thomas',
          subtitle: 'Video • Initial',
          type: ScheduleSlotType.booked,
        ),
      ],
    ),
    ScheduleDayItem(
      weekdayInitial: 'S',
      dayNumber: 27,
      fullDateLabel: 'Sunday, 27 December',
      slots: [
        ScheduleSlotModel(
          time: 'All day',
          title: 'Blocked',
          subtitle: 'Weekly off',
          type: ScheduleSlotType.blocked,
        ),
      ],
    ),
  ];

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

  /// 6 rows (09:00..14:00) x 7 columns (Mon..Sun) matching 18_Weekly_Calendar 1
  final List<List<ScheduleSlotType?>> weeklyMatrix = const [
    // 09:00
    [
      ScheduleSlotType.available,
      null,
      ScheduleSlotType.available,
      ScheduleSlotType.available,
      null,
      ScheduleSlotType.available,
      ScheduleSlotType.available,
    ],
    // 10:00
    [
      null,
      ScheduleSlotType.booked,
      ScheduleSlotType.booked,
      null,
      ScheduleSlotType.booked,
      ScheduleSlotType.booked,
      null,
    ],
    // 11:00
    [
      ScheduleSlotType.followUp,
      ScheduleSlotType.followUp,
      null,
      ScheduleSlotType.followUp,
      ScheduleSlotType.followUp,
      null,
      ScheduleSlotType.followUp,
    ],
    // 12:00
    [
      ScheduleSlotType.blocked,
      null,
      ScheduleSlotType.blocked,
      ScheduleSlotType.blocked,
      null,
      ScheduleSlotType.blocked,
      ScheduleSlotType.blocked,
    ],
    // 13:00
    [
      null,
      ScheduleSlotType.available,
      ScheduleSlotType.available,
      null,
      ScheduleSlotType.available,
      ScheduleSlotType.available,
      null,
    ],
    // 14:00
    [
      ScheduleSlotType.booked,
      ScheduleSlotType.booked,
      null,
      ScheduleSlotType.booked,
      ScheduleSlotType.booked,
      null,
      ScheduleSlotType.booked,
    ],
  ];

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
