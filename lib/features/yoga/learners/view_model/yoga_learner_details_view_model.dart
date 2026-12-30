import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/learners/model/yoga_learners_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/repository/yoga_learners_repository.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_personalised_programme_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaLearnerDetailsParams {
  final int id;
  final String name;
  final String level;
  final String country;

  const YogaLearnerDetailsParams({
    this.id = 0,
    this.name = '',
    this.level = '',
    this.country = '',
  });

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : '';
  }
}

class YogaLearnerDetailsViewModel extends ViewModel {
  final YogaLearnerDetailsParams params;
  final YogaLearnersRepository _repository;
  final TextEditingController reportController = TextEditingController();

  YogaLearnerDetailModel? _detail;
  String? _errorMessage;
  YogaAssignedProgrammeResult? _recentlyAssigned;
  bool _showAssignedBanner = false;

  YogaLearnerDetailsViewModel({
    required this.params,
    YogaLearnersRepository? repository,
  }) : _repository = repository ?? YogaLearnersRepository();

  YogaLearnerDetailModel? get detail => _detail;
  String? get errorMessage => _errorMessage;
  YogaAssignedProgrammeResult? get recentlyAssigned => _recentlyAssigned;
  bool get hasAssignedBanner =>
      _showAssignedBanner || _recentlyAssigned != null;

  int get learnerId => _detail?.id ?? params.id;
  String get name => _detail?.name ?? params.name;
  String get firstName => _detail?.firstName ?? params.firstName;
  String get level => _detail?.level ?? params.level;
  String get country => _detail?.displayCountry ?? params.country;

  String get initials {
    if (_detail != null) return _detail!.initials;
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.isNotEmpty && parts.first.isNotEmpty
        ? parts.first.substring(0, 1).toUpperCase()
        : '?';
  }

  String get metaLine => [
        if (level.isNotEmpty) level,
        if (country.isNotEmpty) country,
      ].join(' • ');

  YogaAssignedProgrammeModel? get assignedProgrammeModel =>
      _detail?.assignedProgramme;

  String get assignedProgrammeName =>
      _recentlyAssigned?.programmeName ??
      _detail?.assignedProgramme?.name ??
      'No programme assigned yet';

  bool get hasProgramme =>
      _recentlyAssigned != null || _detail?.assignedProgramme != null;

  int get completedPractices => _detail?.weeklyPractice.completed ?? 0;
  int get scheduledPractices => _detail?.weeklyPractice.scheduled ?? 0;
  int get weeklyPercent => _detail?.weeklyPractice.percentage ?? 0;
  double get weeklyProgress => (weeklyPercent / 100.0).clamp(0.0, 1.0);

  String get weeklyCaption =>
      '$completedPractices of $scheduledPractices scheduled practices';

  int get attendedClasses => _detail?.attendance.attended ?? 0;
  int get totalClasses => _detail?.attendance.total ?? 0;

  String get attendanceSubtitle =>
      '$attendedClasses of $totalClasses live classes attended';

  Future<void> fetchLearnerDetails({bool showLoader = true}) async {
    if (params.id <= 0) return;

    _errorMessage = null;
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getLearnerDetail(
        id: params.id,
        onSuccess: (response) {
          _detail = response;
          _errorMessage = null;
          reportController.text = response.weeklyReportNote;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load learner details.';
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load learner details.';
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
    }
  }

  void applyAssignedProgramme(YogaAssignedProgrammeResult result) {
    _recentlyAssigned = result;
    _showAssignedBanner = true;
    notifyListeners();
    fetchLearnerDetails(showLoader: false);
  }

  void applyUpdatedDetail(YogaLearnerDetailModel updated) {
    _detail = updated;
    _showAssignedBanner = true;
    reportController.text = updated.weeklyReportNote;
    notifyListeners();
  }

  void saveWeeklyReport() {
    if (reportController.text.trim().isEmpty) {
      showToast('Please enter a weekly report note first.', isError: true);
      return;
    }
    showToast('Weekly report saved.');
  }

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }
}
