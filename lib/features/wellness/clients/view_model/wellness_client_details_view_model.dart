import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/wellness/clients/model/wellness_clients_model.dart';
import 'package:zemyora_doctor/features/wellness/clients/repository/wellness_clients_repository.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_last_coaching_session_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessClientDetailsParams {
  final int id;
  final String name;
  final String statusCountryMeta;
  final String wellnessGoal;
  final String assignedPlan;
  final int completedHabits;
  final int totalHabits;
  final String lastSessionSummary;

  const WellnessClientDetailsParams({
    this.id = 1,
    this.name = '',
    this.statusCountryMeta = '',
    this.wellnessGoal = '',
    this.assignedPlan = '',
    this.completedHabits = 0,
    this.totalHabits = 0,
    this.lastSessionSummary = '',
  });
}

class WellnessClientDetailsViewModel extends ViewModel {
  final WellnessClientDetailsParams params;
  final WellnessClientsRepository _repository;
  final TextEditingController noteController = TextEditingController();

  WellnessClientDetailModel? _detail;

  WellnessClientDetailsViewModel({
    required this.params,
    WellnessClientsRepository? repository,
  }) : _repository = repository ?? WellnessClientsRepository();

  WellnessClientDetailModel? get detail => _detail;

  String get clientName =>
      (_detail?.name.isNotEmpty == true) ? _detail!.name : params.name;

  String get statusCountryMeta {
    if (_detail != null) {
      final status = _detail!.statusLabel.isNotEmpty
          ? _detail!.statusLabel
          : _detail!.status;
      final country = _countryDisplay(_detail!.country);
      if (status.isNotEmpty && country.isNotEmpty) {
        return '$status • $country';
      }
      return status.isNotEmpty ? status : country;
    }
    return params.statusCountryMeta;
  }

  String get wellnessGoal {
    if (_detail != null && _detail!.wellnessGoal.isNotEmpty) {
      return _detail!.wellnessGoal;
    }
    if (_detail?.assignedPlan?.wellnessGoal.isNotEmpty == true) {
      return _detail!.assignedPlan!.wellnessGoal;
    }
    return params.wellnessGoal.isNotEmpty
        ? params.wellnessGoal
        : 'No wellness goal set';
  }

  String get assignedPlanName {
    if (_detail?.assignedPlan != null && _detail!.assignedPlan!.name.isNotEmpty) {
      return _detail!.assignedPlan!.name;
    }
    return params.assignedPlan.isNotEmpty
        ? params.assignedPlan
        : 'No plan assigned yet';
  }

  bool get hasAssignedPlan => _detail?.assignedPlan != null;

  int get completedHabits =>
      _detail?.weeklyHabitCompletion?.completed ?? params.completedHabits;

  int get totalHabits =>
      _detail?.weeklyHabitCompletion?.total ?? params.totalHabits;

  double get habitProgress {
    if (_detail?.weeklyHabitCompletion != null) {
      return (_detail!.weeklyHabitCompletion!.percentage / 100.0)
          .clamp(0.0, 1.0);
    }
    return totalHabits > 0
        ? (completedHabits / totalHabits).clamp(0.0, 1.0)
        : 0.0;
  }

  int get habitPercent =>
      _detail?.weeklyHabitCompletion?.percentage ??
      (habitProgress * 100).round();

  String get habitCaption =>
      '$completedHabits of $totalHabits self-reported habits';

  bool get hasLastSession => _detail?.lastCoachingSession != null;

  String get lastSessionSummary {
    final s = _detail?.lastCoachingSession;
    if (s == null) {
      return params.lastSessionSummary.isNotEmpty
          ? params.lastSessionSummary
          : 'No coaching sessions yet';
    }
    final dt = DateTime.tryParse(s.completedAt)?.toLocal();
    final datePart = dt != null ? DateFormat('d MMM').format(dt) : '';
    if (datePart.isNotEmpty && s.title.isNotEmpty) {
      return '$datePart • ${s.title}';
    }
    return s.title.isNotEmpty ? s.title : datePart;
  }

  String _countryDisplay(String code) {
    switch (code.trim().toUpperCase()) {
      case 'IN':
        return 'India';
      case 'AE':
        return 'UAE';
      case 'US':
        return 'United States';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'SG':
        return 'Singapore';
      case 'AU':
        return 'Australia';
      default:
        return code;
    }
  }

  WellnessHabitIconType _iconForHabit(int index) {
    switch (index % 3) {
      case 0:
        return WellnessHabitIconType.leaf;
      case 1:
        return WellnessHabitIconType.clock;
      default:
        return WellnessHabitIconType.note;
    }
  }

  WellnessPlanParams buildPlanParams({bool isCreate = false}) {
    final plan = _detail?.assignedPlan;
    final habits = plan != null
        ? List.generate(
            plan.dailyHabits.length,
            (i) {
              final h = plan.dailyHabits[i];
              return WellnessHabitItem(
                id: 'h_$i',
                title: h.name,
                description: h.description,
                frequency: h.frequency,
                timeOfDay: h.timeOfDay,
                iconType: _iconForHabit(i),
              );
            },
          )
        : null;

    return WellnessPlanParams(
      clientId: _detail?.id ?? params.id,
      clientName: clientName,
      clientStatus: _detail?.statusLabel.isNotEmpty == true
          ? _detail!.statusLabel
          : 'Current client',
      planStatusLabel: plan?.status.toUpperCase() == 'ACTIVE'
          ? 'Active plan'
          : (plan?.status ?? 'Active plan'),
      programmeName: plan?.name ?? assignedPlanName,
      wellnessGoal: plan?.wellnessGoal.isNotEmpty == true
          ? plan!.wellnessGoal
          : wellnessGoal,
      startDate: plan != null ? DateTime.tryParse(plan.startDate) : null,
      durationDays:
          (plan != null && plan.durationDays > 0) ? plan.durationDays : 7,
      dailyReminder: plan?.dailyReminder ?? '07:00 AM',
      nextCheckIn:
          plan != null ? DateTime.tryParse(plan.nextCheckinDate) : null,
      completedHabits: completedHabits,
      totalHabits: totalHabits,
      habits: habits,
      weeklyProgressNote: noteController.text.trim(),
      isCreate: isCreate || plan == null,
    );
  }

  WellnessLastCoachingSessionParams buildLastSessionParams() {
    final s = _detail?.lastCoachingSession;
    final completedDt =
        s != null ? DateTime.tryParse(s.completedAt)?.toLocal() : null;
    final recDt =
        s != null ? DateTime.tryParse(s.recommendedCheckinDate) : null;

    return WellnessLastCoachingSessionParams(
      clientId: _detail?.id ?? params.id,
      clientName: clientName,
      statusCountryMeta: statusCountryMeta,
      sessionDateHeader:
          completedDt != null ? DateFormat('d MMMM').format(completedDt) : '',
      sessionTitle: 'Completed session',
      sessionDateTime: completedDt != null
          ? DateFormat('d MMM yyyy • hh:mm a').format(completedDt)
          : '',
      coachingTopic: s?.title ?? '',
      coachingFormat: s?.sessionFormat ?? '',
      coachingSummary: s?.summary ?? '',
      recommendedCheckIn:
          recDt != null ? DateFormat('d MMMM yyyy').format(recDt) : '',
    );
  }

  Future<void> fetchClientDetail({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getClientDetail(
        clientId: params.id,
        onSuccess: (response) {
          _detail = response;
          noteController.text = response.weeklyProgressNote;
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load client details.',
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

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }
}
