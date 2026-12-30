import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/wellness/clients/model/wellness_clients_model.dart';
import 'package:zemyora_doctor/features/wellness/plans/model/wellness_client_plan_model.dart';
import 'package:zemyora_doctor/features/wellness/plans/repository/wellness_plans_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum WellnessHabitIconType { leaf, clock, note }

class WellnessHabitItem {
  final String id;
  final String title;
  final String description;
  final String frequency;
  final String timeOfDay;
  final WellnessHabitIconType iconType;

  const WellnessHabitItem({
    required this.id,
    required this.title,
    required this.description,
    required this.frequency,
    required this.timeOfDay,
    required this.iconType,
  });

  String get scheduleLabel => '$frequency • $timeOfDay';

  IconData get iconData {
    switch (iconType) {
      case WellnessHabitIconType.leaf:
        return Icons.eco_outlined;
      case WellnessHabitIconType.clock:
        return Icons.access_time_rounded;
      case WellnessHabitIconType.note:
        return Icons.description_outlined;
    }
  }

  WellnessHabitItem copyWith({
    String? title,
    String? description,
    String? frequency,
    String? timeOfDay,
    WellnessHabitIconType? iconType,
  }) {
    return WellnessHabitItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      iconType: iconType ?? this.iconType,
    );
  }
}

class WellnessPlanParams {
  final int clientId;
  final String clientName;
  final String clientStatus;
  final String planStatusLabel;
  final String programmeName;
  final String wellnessGoal;
  final DateTime? startDate;
  final int durationDays;
  final String dailyReminder;
  final DateTime? nextCheckIn;
  final int completedHabits;
  final int totalHabits;
  final List<WellnessHabitItem>? habits;
  final String weeklyProgressNote;
  final bool isCreate;

  const WellnessPlanParams({
    this.clientId = 1,
    this.clientName = 'Priya',
    this.clientStatus = 'Current client',
    this.planStatusLabel = 'Active plan',
    this.programmeName = '7-day daily habits journey',
    this.wellnessGoal = 'Build a consistent everyday routine',
    this.startDate,
    this.durationDays = 7,
    this.dailyReminder = '07:00 AM',
    this.nextCheckIn,
    this.completedHabits = 4,
    this.totalHabits = 6,
    this.habits,
    this.weeklyProgressNote = '',
    this.isCreate = false,
  });
}

class WellnessPlanViewModel extends ViewModel {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<int> durationOptions = [7, 14, 21, 30];
  static const List<String> frequencyOptions = [
    'Every day',
    'Weekdays',
    '3x a week',
    'Weekends',
  ];
  static const List<String> timeOfDayOptions = [
    'Morning',
    'Afternoon',
    'Evening',
    'Anytime',
  ];

  final WellnessPlanParams params;
  final WellnessPlansRepository _repository;
  late final TextEditingController programmeNameController;
  late final TextEditingController wellnessGoalController;

  late DateTime _startDate;
  late int _durationDays;
  late TimeOfDay _reminderTime;
  late DateTime _nextCheckInDate;
  late List<WellnessHabitItem> _habits;

  WellnessPlanViewModel({
    required this.params,
    WellnessPlansRepository? repository,
  }) : _repository = repository ?? WellnessPlansRepository() {
    programmeNameController = TextEditingController(
      text: params.isCreate ? '' : params.programmeName,
    );
    wellnessGoalController = TextEditingController(text: params.wellnessGoal);
    _startDate = params.startDate ?? DateTime(2026, 12, 28);
    _durationDays = params.durationDays;
    _reminderTime = _parseTimeOfDay(params.dailyReminder);
    _nextCheckInDate = params.nextCheckIn ?? DateTime(2027, 1, 5);
    _habits = List<WellnessHabitItem>.from(
      params.habits ?? _defaultHabits,
    );
  }

  static const List<WellnessHabitItem> _defaultHabits = [
    WellnessHabitItem(
      id: 'h1',
      title: 'Morning routine',
      description: 'A consistent morning check-in',
      frequency: 'Every day',
      timeOfDay: 'Morning',
      iconType: WellnessHabitIconType.leaf,
    ),
    WellnessHabitItem(
      id: 'h2',
      title: 'Evening wind-down',
      description: 'Set aside time to relax',
      frequency: 'Every day',
      timeOfDay: 'Evening',
      iconType: WellnessHabitIconType.clock,
    ),
    WellnessHabitItem(
      id: 'h3',
      title: 'Daily reflection',
      description: 'Record one habit completed',
      frequency: 'Every day',
      timeOfDay: 'Evening',
      iconType: WellnessHabitIconType.note,
    ),
  ];

  DateTime get startDate => _startDate;
  int get durationDays => _durationDays;
  TimeOfDay get reminderTime => _reminderTime;
  DateTime get nextCheckInDate => _nextCheckInDate;
  List<WellnessHabitItem> get habits => List.unmodifiable(_habits);

  DateTime get endDate =>
      _startDate.add(Duration(days: (_durationDays - 1).clamp(0, 365)));

  String get formattedStartDate => _formatDate(_startDate);
  String get formattedEndDate => _formatDate(endDate);
  String get formattedNextCheckIn => _formatDate(_nextCheckInDate);
  String get durationLabel => '$_durationDays days';
  String get dateRangeSummary =>
      '$formattedStartDate – $formattedEndDate • $_durationDays days';

  String get formattedReminder {
    final hour12 = _reminderTime.hourOfPeriod == 0
        ? 12
        : _reminderTime.hourOfPeriod;
    final h = hour12.toString().padLeft(2, '0');
    final m = _reminderTime.minute.toString().padLeft(2, '0');
    final period = _reminderTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  double get habitProgress => params.totalHabits > 0
      ? (params.completedHabits / params.totalHabits).clamp(0.0, 1.0)
      : 0.0;

  int get habitPercent => (habitProgress * 100).round();

  String get habitCaption =>
      '${params.completedHabits} of ${params.totalHabits} self-reported habits';

  void setStartDate(DateTime date) {
    _startDate = date;
    notifyListeners();
  }

  void setDurationDays(int days) {
    _durationDays = days;
    notifyListeners();
  }

  void setReminderTime(TimeOfDay time) {
    _reminderTime = time;
    notifyListeners();
  }

  void setNextCheckInDate(DateTime date) {
    _nextCheckInDate = date;
    notifyListeners();
  }

  void addHabit({
    required String title,
    required String description,
    required String frequency,
    required String timeOfDay,
    required WellnessHabitIconType iconType,
  }) {
    _habits.add(
      WellnessHabitItem(
        id: 'h_${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        description: description.trim().isEmpty
            ? 'Daily wellness habit'
            : description.trim(),
        frequency: frequency,
        timeOfDay: timeOfDay,
        iconType: iconType,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String title,
    required String description,
    required String frequency,
    required String timeOfDay,
    required WellnessHabitIconType iconType,
  }) {
    final idx = _habits.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    _habits[idx] = _habits[idx].copyWith(
      title: title.trim(),
      description: description.trim().isEmpty
          ? _habits[idx].description
          : description.trim(),
      frequency: frequency,
      timeOfDay: timeOfDay,
      iconType: iconType,
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void applyUpdatedParams(WellnessPlanParams updated) {
    programmeNameController.text = updated.programmeName;
    wellnessGoalController.text = updated.wellnessGoal;
    if (updated.startDate != null) _startDate = updated.startDate!;
    _durationDays = updated.durationDays;
    _reminderTime = _parseTimeOfDay(updated.dailyReminder);
    if (updated.nextCheckIn != null) _nextCheckInDate = updated.nextCheckIn!;
    if (updated.habits != null) {
      _habits = List<WellnessHabitItem>.from(updated.habits!);
    }
    notifyListeners();
  }

  WellnessPlanParams toParams() {
    return WellnessPlanParams(
      clientId: params.clientId,
      clientName: params.clientName,
      clientStatus: params.clientStatus,
      planStatusLabel: params.planStatusLabel,
      programmeName: programmeNameController.text.trim(),
      wellnessGoal: wellnessGoalController.text.trim(),
      startDate: _startDate,
      durationDays: _durationDays,
      dailyReminder: formattedReminder,
      nextCheckIn: _nextCheckInDate,
      completedHabits: params.completedHabits,
      totalHabits: params.totalHabits,
      habits: List<WellnessHabitItem>.from(_habits),
      weeklyProgressNote: params.weeklyProgressNote,
      isCreate: false,
    );
  }

  Future<void> savePlan(BuildContext context) async {
    if (isLoading) return;
    final error = validate();
    if (error != null) {
      showToast(error, isError: true);
      return;
    }

    final apiDate = DateFormat('yyyy-MM-dd');
    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveClientPlan(
        clientId: params.clientId,
        request: WellnessSavePlanRequestModel(
          name: programmeNameController.text.trim(),
          wellnessGoal: wellnessGoalController.text.trim(),
          startDate: apiDate.format(_startDate),
          durationDays: _durationDays,
          dailyHabits: _habits
              .map(
                (h) => WellnessDailyHabitApiModel(
                  name: h.title,
                  description: h.description,
                  frequency: h.frequency,
                  timeOfDay: h.timeOfDay,
                ),
              )
              .toList(),
          dailyReminder: formattedReminder,
          nextCheckinDate: apiDate.format(_nextCheckInDate),
          weeklyProgressNote: params.weeklyProgressNote,
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Wellness plan saved successfully.',
          );
          Navigator.pop(context, toParams());
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save wellness plan. Please try again.',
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

  String? validate() {
    if (programmeNameController.text.trim().isEmpty) {
      return 'Please enter a programme name.';
    }
    if (wellnessGoalController.text.trim().isEmpty) {
      return 'Please enter a wellness goal.';
    }
    if (_habits.isEmpty) {
      return 'Please add at least one daily habit.';
    }
    return null;
  }

  static String _formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  static TimeOfDay _parseTimeOfDay(String value) {
    final parts = value.trim().split(' ');
    if (parts.length == 2) {
      final hm = parts[0].split(':');
      if (hm.length == 2) {
        var hour = int.tryParse(hm[0]) ?? 7;
        final minute = int.tryParse(hm[1]) ?? 0;
        final isPm = parts[1].toUpperCase() == 'PM';
        if (isPm && hour < 12) hour += 12;
        if (!isPm && hour == 12) hour = 0;
        return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
      }
    }
    return const TimeOfDay(hour: 7, minute: 0);
  }

  @override
  void dispose() {
    programmeNameController.dispose();
    wellnessGoalController.dispose();
    super.dispose();
  }
}
