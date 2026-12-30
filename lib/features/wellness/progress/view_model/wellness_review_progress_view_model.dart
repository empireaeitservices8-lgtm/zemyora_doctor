import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/wellness/home/model/wellness_home_model.dart';
import 'package:zemyora_doctor/features/wellness/progress/model/wellness_checkin_review_model.dart';
import 'package:zemyora_doctor/features/wellness/progress/repository/wellness_progress_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum HabitDayStatus { done, notDone, notDue }

class HabitCalendarDay {
  final String letter;
  final String dateNum;
  final bool isToday;

  const HabitCalendarDay({
    required this.letter,
    required this.dateNum,
    this.isToday = false,
  });
}

class HabitUpdateRow {
  final String title;
  final List<HabitDayStatus> statuses;

  const HabitUpdateRow({
    required this.title,
    required this.statuses,
  });
}

class WellnessReviewProgressParams {
  final int id;
  final String clientName;
  final String programmeName;
  final String submittedDateLabel;
  final WellnessCheckinReadyModel? checkin;

  const WellnessReviewProgressParams({
    this.id = 1,
    this.clientName = '',
    this.programmeName = '',
    this.submittedDateLabel = '',
    this.checkin,
  });
}

class WellnessReviewProgressViewModel extends ViewModel {
  static const List<String> _weekdayLetters = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  final WellnessReviewProgressParams params;
  final WellnessProgressRepository _repository;
  late final TextEditingController feedbackController;

  late DateTime _nextCheckInDate;
  late final List<HabitCalendarDay> _calendarDays;
  late final List<HabitUpdateRow> _habitRows;
  late final String _dateRangeLabel;

  WellnessReviewProgressViewModel({
    required this.params,
    WellnessProgressRepository? repository,
  }) : _repository = repository ?? WellnessProgressRepository() {
    final c = params.checkin;
    feedbackController = TextEditingController(text: c?.coachFeedback ?? '');

    final parsedNext = c?.nextCheckinDate != null
        ? DateTime.tryParse(c!.nextCheckinDate!)
        : null;
    _nextCheckInDate =
        parsedNext ?? DateTime.now().add(const Duration(days: 7));

    // Build 7-day window starting from earliest habit entry date (or due date - 1)
    DateTime startDate = DateTime.now().subtract(const Duration(days: 1));
    final allDates = <DateTime>[];
    if (c != null) {
      for (final habit in c.habits) {
        for (final key in habit.entries.keys) {
          final dt = DateTime.tryParse(key);
          if (dt != null) allDates.add(dt);
        }
      }
      if (allDates.isNotEmpty) {
        allDates.sort();
        startDate = allDates.first;
      } else {
        final due = DateTime.tryParse(c.dueDate);
        if (due != null) {
          startDate = due.subtract(const Duration(days: 1));
        }
      }
    }

    final windowDates = List.generate(
      7,
      (i) => DateTime(startDate.year, startDate.month, startDate.day + i),
    );
    final now = DateTime.now();
    _calendarDays = windowDates.map((d) {
      final isToday =
          d.year == now.year && d.month == now.month && d.day == now.day;
      return HabitCalendarDay(
        letter: _weekdayLetters[d.weekday - 1],
        dateNum: d.day.toString(),
        isToday: isToday,
      );
    }).toList();

    _dateRangeLabel =
        '${DateFormat('d MMM').format(windowDates.first)} – ${DateFormat('d MMM').format(windowDates.last)}';

    final keyFormat = DateFormat('yyyy-MM-dd');
    _habitRows = (c?.habits ?? const []).map((h) {
      final statuses = windowDates.map((d) {
        final raw = (h.entries[keyFormat.format(d)] ?? '').toUpperCase();
        if (raw == 'DONE' || raw == 'COMPLETED') {
          return HabitDayStatus.done;
        }
        if (raw == 'NOT_DONE' || raw == 'MISSED' || raw == 'SKIPPED') {
          return HabitDayStatus.notDone;
        }
        return HabitDayStatus.notDue;
      }).toList();
      return HabitUpdateRow(title: h.name, statuses: statuses);
    }).toList();
  }

  int get checkinId => params.checkin?.id ?? params.id;
  int get completionPercent => params.checkin?.habitCompletionPct ?? 0;
  double get completionProgress => (completionPercent / 100.0).clamp(0.0, 1.0);
  String get completionCaption =>
      '${params.checkin?.habitsCompleted ?? 0} of ${params.checkin?.habitsTotal ?? 0} self-reported habit entries';
  String get dateRangeLabel => _dateRangeLabel;
  String get clientNote => params.checkin?.clientNote ?? '';

  DateTime get nextCheckInDate => _nextCheckInDate;
  String get formattedNextCheckIn =>
      DateFormat('d MMM yyyy').format(_nextCheckInDate);

  List<HabitCalendarDay> get calendarDays => _calendarDays;
  List<HabitUpdateRow> get habitRows => _habitRows;

  void setNextCheckInDate(DateTime date) {
    _nextCheckInDate = date;
    notifyListeners();
  }

  Future<void> sendAndMarkReviewed(BuildContext context) async {
    if (isLoading) return;
    if (feedbackController.text.trim().isEmpty) {
      showToast('Please write your feedback before sending', isError: true);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _repository.reviewCheckin(
        checkinId: checkinId,
        request: WellnessCheckinReviewRequestModel(
          coachFeedback: feedbackController.text.trim(),
          nextCheckinDate: DateFormat('yyyy-MM-dd').format(_nextCheckInDate),
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Feedback sent and check-in marked reviewed.',
          );
          Navigator.pop(context, true);
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to submit review. Please try again.',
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
    feedbackController.dispose();
    super.dispose();
  }
}
