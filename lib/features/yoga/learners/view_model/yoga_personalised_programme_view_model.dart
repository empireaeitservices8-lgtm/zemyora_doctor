import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/yoga/learners/model/yoga_learners_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/repository/yoga_learners_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaPersonalisedProgrammeParams {
  final int learnerId;
  final String learnerFirstName;
  final String initialProgramme;
  final String initialLevel;

  const YogaPersonalisedProgrammeParams({
    this.learnerId = 0,
    this.learnerFirstName = '',
    this.initialProgramme = '',
    this.initialLevel = 'Beginner',
  });
}

class YogaPracticeOption {
  final int? id;
  final String title;
  final String level;
  final String duration;

  const YogaPracticeOption({
    this.id,
    required this.title,
    required this.level,
    required this.duration,
  });

  factory YogaPracticeOption.fromSummary(YogaPracticeSummary summary) {
    return YogaPracticeOption(
      id: summary.id,
      title: summary.title,
      level: summary.levelLabel.isNotEmpty ? summary.levelLabel : summary.level,
      duration: summary.durationLabel,
    );
  }

  String get metaSubtitle =>
      [if (level.isNotEmpty) level, if (duration.isNotEmpty) duration]
          .join(' • ');

  String get cardSubtitle =>
      [if (title.isNotEmpty) title, if (duration.isNotEmpty) duration]
          .join(' • ');
}

class YogaAssignedProgrammeResult {
  final String programmeName;
  final String dateRange;
  final String level;
  final YogaPracticeOption yoga;
  final YogaPracticeOption meditation;
  final YogaPracticeOption breathing;

  const YogaAssignedProgrammeResult({
    required this.programmeName,
    required this.dateRange,
    required this.level,
    required this.yoga,
    required this.meditation,
    required this.breathing,
  });
}

class YogaPersonalisedProgrammeViewModel extends ViewModel {
  static const List<String> levelOptions = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'All levels',
  ];

  static const List<String> reminderOptions = [
    'Every morning • 7:00 AM',
    'Every morning • 8:00 AM',
    'Every evening • 6:00 PM',
    'Every evening • 7:30 PM',
  ];

  final YogaPersonalisedProgrammeParams params;
  final YogaLearnersRepository _repository;
  final TextEditingController programmeController;

  String _learnerFirstName;
  String _selectedLevel;
  DateTime _startDate = DateTime.now().add(const Duration(days: 5));
  int _durationDays = 7;
  bool _isSaving = false;
  YogaPracticeOption? _selectedYoga;
  YogaPracticeOption? _selectedMeditation;
  YogaPracticeOption? _selectedBreathing;
  String _selectedReminder = reminderOptions.first;

  YogaPersonalisedProgrammeViewModel({
    required this.params,
    YogaLearnersRepository? repository,
  })  : _repository = repository ?? YogaLearnersRepository(),
        programmeController =
            TextEditingController(text: params.initialProgramme),
        _learnerFirstName = params.learnerFirstName,
        _selectedLevel =
            params.initialLevel.isNotEmpty ? params.initialLevel : 'Beginner';

  String get learnerFirstName =>
      _learnerFirstName.isNotEmpty ? _learnerFirstName : 'learner';
  String get subtitle => 'Assign a practice plan to $learnerFirstName';
  String get selectedLevel => _selectedLevel;
  DateTime get startDate => _startDate;
  bool get isSaving => _isSaving;
  String get formattedStartDate => DateFormat('d MMM yyyy').format(_startDate);
  YogaPracticeOption? get selectedYoga => _selectedYoga;
  YogaPracticeOption? get selectedMeditation => _selectedMeditation;
  YogaPracticeOption? get selectedBreathing => _selectedBreathing;
  String get selectedReminder => _selectedReminder;

  String get yogaSubtitle =>
      _selectedYoga?.cardSubtitle ?? 'Choose a yoga practice';
  String get meditationSubtitle =>
      _selectedMeditation?.cardSubtitle ?? 'Choose a meditation practice';
  String get breathingSubtitle =>
      _selectedBreathing?.cardSubtitle ?? 'Choose a breathing practice';

  String get formattedDateRange {
    final end = _startDate.add(Duration(days: (_durationDays - 1).clamp(0, 365)));
    if (_startDate.month == end.month && _startDate.year == end.year) {
      return '${_startDate.day}–${end.day} ${DateFormat('MMM yyyy').format(end)}';
    }
    return '${DateFormat('d MMM').format(_startDate)}–${DateFormat('d MMM yyyy').format(end)}';
  }

  Future<void> fetchProgramme() async {
    if (params.learnerId <= 0) return;

    isLoading = true;
    try {
      await _repository.getLearnerProgramme(
        learnerId: params.learnerId,
        onSuccess: (response) {
          if (response.patientName.isNotEmpty) {
            _learnerFirstName =
                response.patientName.trim().split(RegExp(r'\s+')).first;
          }
          final prog = response.programme;
          if (prog != null) {
            if (prog.name.isNotEmpty) {
              programmeController.text = prog.name;
            }
            if (prog.level.isNotEmpty) {
              _selectedLevel = prog.level;
            }
            final parsedStart = DateTime.tryParse(prog.startDate);
            if (parsedStart != null) {
              _startDate = parsedStart;
            }
            if (prog.durationDays > 0) {
              _durationDays = prog.durationDays;
            }
            if (prog.reminderTime.isNotEmpty) {
              _selectedReminder = prog.reminderTime;
            }
            if (prog.yogaPractice != null) {
              _selectedYoga =
                  YogaPracticeOption.fromSummary(prog.yogaPractice!);
            }
            if (prog.meditationPractice != null) {
              _selectedMeditation =
                  YogaPracticeOption.fromSummary(prog.meditationPractice!);
            }
            if (prog.breathingPractice != null) {
              _selectedBreathing =
                  YogaPracticeOption.fromSummary(prog.breathingPractice!);
            }
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to load programme.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to load programme.', isError: true);
    } finally {
      isLoading = false;
    }
  }

  Future<List<YogaPracticeOption>> fetchPractices({
    required String category,
    String query = '',
  }) async {
    List<YogaPracticeOption> results = const [];
    try {
      await _repository.getPractices(
        category: category,
        query: query,
        onSuccess: (response) {
          results = response.results
              .map(YogaPracticeOption.fromSummary)
              .toList();
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to load practices.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to load practices.', isError: true);
    }
    return results;
  }

  void setLevel(String value) {
    _selectedLevel = value;
    notifyListeners();
  }

  void setStartDate(DateTime date) {
    _startDate = date;
    notifyListeners();
  }

  void setYogaPractice(YogaPracticeOption value) {
    _selectedYoga = value;
    notifyListeners();
  }

  void setMeditationPractice(YogaPracticeOption value) {
    _selectedMeditation = value;
    notifyListeners();
  }

  void setBreathingPractice(YogaPracticeOption value) {
    _selectedBreathing = value;
    notifyListeners();
  }

  void setReminder(String value) {
    _selectedReminder = value;
    notifyListeners();
  }

  Future<void> saveAndAssign(BuildContext context) async {
    if (_isSaving) return;

    final name = programmeController.text.trim();
    if (name.isEmpty) {
      showToast('Please enter a programme name', isError: true);
      return;
    }

    if (params.learnerId <= 0) {
      showToast('Invalid learner ID.', isError: true);
      return;
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _repository.assignLearnerProgramme(
        learnerId: params.learnerId,
        name: name,
        level: _selectedLevel,
        startDate: DateFormat('yyyy-MM-dd').format(_startDate),
        durationDays: _durationDays,
        yogaPracticeId: _selectedYoga?.id,
        meditationPracticeId: _selectedMeditation?.id,
        breathingPracticeId: _selectedBreathing?.id,
        reminderTime: _selectedReminder,
        onSuccess: (response) {
          showToast(
            response.message ?? 'Programme assigned successfully',
          );
          if (context.mounted) {
            Navigator.pop(context, response);
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to assign programme.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to assign programme.', isError: true);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    programmeController.dispose();
    super.dispose();
  }
}
