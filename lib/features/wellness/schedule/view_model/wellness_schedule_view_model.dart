import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/wellness/schedule/model/wellness_schedule_model.dart';
import 'package:zemyora_doctor/features/wellness/schedule/repository/wellness_schedule_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum SchedulePlanDotType { active, due, completed }

class WellnessSchedulePlanItem {
  final int id;
  final int clientId;
  final String clientName;
  final String programmeName;
  final String dueLabel;
  final bool isDueToday;
  final int habitsDone;
  final int habitsTotal;

  const WellnessSchedulePlanItem({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.programmeName,
    required this.dueLabel,
    required this.isDueToday,
    required this.habitsDone,
    required this.habitsTotal,
  });

  String get habitsCaption => '$habitsDone/$habitsTotal habits done today';
}

class WellnessScheduleViewModel extends ViewModel {
  static final DateFormat _apiDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _apiMonthFormat = DateFormat('yyyy-MM');

  final WellnessScheduleRepository _repository;
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  Set<String> _activeDates = const {};
  Set<String> _dueDates = const {};
  Set<String> _completedDates = const {};
  List<WellnessSchedulePlanItem> _dayPlans = const [];

  WellnessScheduleViewModel({WellnessScheduleRepository? repository})
      : _repository = repository ?? WellnessScheduleRepository() {
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(now.year, now.month, 1);
  }

  DateTime get focusedMonth => _focusedMonth;
  DateTime get selectedDate => _selectedDate;
  List<WellnessSchedulePlanItem> get dayPlans => _dayPlans;

  String get monthYearLabel => DateFormat('MMMM yyyy').format(_focusedMonth);
  String get selectedDateHeading =>
      DateFormat('EEEE, d MMMM').format(_selectedDate);

  bool get isSelectedToday {
    final now = DateTime.now();
    return isSameDay(_selectedDate, now);
  }

  int get leadingEmptySlots {
    // Monday = 1 -> 0 empty, Sunday = 7 -> 6 empty
    return _focusedMonth.weekday - DateTime.monday;
  }

  int get daysInMonth {
    final nextMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);
    return nextMonth.day;
  }

  List<SchedulePlanDotType> dotsForDate(DateTime date) {
    final key = _apiDateFormat.format(date);
    final dots = <SchedulePlanDotType>[];
    if (_activeDates.contains(key)) {
      dots.add(SchedulePlanDotType.active);
    }
    if (_dueDates.contains(key)) {
      dots.add(SchedulePlanDotType.due);
    }
    if (_completedDates.contains(key)) {
      dots.add(SchedulePlanDotType.completed);
    }
    return dots;
  }

  String get daySummarySubtitle {
    final dueCount = _dayPlans.where((p) => p.isDueToday).length;
    final planWord = _dayPlans.length == 1 ? 'active plan' : 'active plans';
    return '${_dayPlans.length} $planWord • $dueCount due today';
  }

  String get nextPlanDueSubtitle {
    if (_dueDates.isEmpty) return 'No upcoming due plans';
    final sorted = _dueDates
        .map(DateTime.tryParse)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (sorted.isEmpty) return 'No upcoming due plans';
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final next = sorted.firstWhere(
      (d) => !d.isBefore(todayDate),
      orElse: () => sorted.last,
    );
    return DateFormat('d MMMM yyyy').format(next);
  }

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  WellnessSchedulePlanItem _mapResult(WellnessScheduleResultItem item) {
    final dt = DateTime.tryParse(item.dueDate);
    final now = DateTime.now();
    final isToday = dt != null && isSameDay(dt, now);
    final formatted = dt != null
        ? (isToday
            ? 'Plan due today • ${DateFormat('d MMM').format(dt)}'
            : 'Plan due • ${DateFormat('d MMM yyyy').format(dt)}')
        : 'Plan due';
    return WellnessSchedulePlanItem(
      id: item.id,
      clientId: item.clientId,
      clientName: item.clientName,
      programmeName: item.planName,
      dueLabel: formatted,
      isDueToday: isToday,
      habitsDone: item.habitsDoneToday,
      habitsTotal: item.habitsTotal,
    );
  }

  Future<void> fetchSchedule({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getSchedule(
        month: _apiMonthFormat.format(_focusedMonth),
        date: _apiDateFormat.format(_selectedDate),
        onSuccess: (response) {
          _activeDates = response.activeDates;
          _dueDates = response.dueDates;
          _completedDates = response.completedDates;
          _dayPlans = response.results.map(_mapResult).toList();
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load schedule.',
              isError: true,
            );
          }
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
    fetchSchedule();
  }

  void jumpToToday() {
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(now.year, now.month, 1);
    notifyListeners();
    fetchSchedule();
  }

  void previousMonth() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
    _selectedDate = _focusedMonth;
    notifyListeners();
    fetchSchedule();
  }

  void nextMonth() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    _selectedDate = _focusedMonth;
    notifyListeners();
    fetchSchedule();
  }
}
