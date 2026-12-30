import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/learners/model/yoga_learners_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/repository/yoga_learners_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

export 'package:zemyora_doctor/features/yoga/learners/model/yoga_learners_model.dart'
    show YogaLearnerItemModel, YogaLearnersCounts, YogaStudentsTab;

class YogaLearnersViewModel extends ViewModel {
  final YogaLearnersRepository _repository;
  final TextEditingController searchController = TextEditingController();

  YogaStudentsTab _selectedTab = YogaStudentsTab.all;
  String _searchQuery = '';
  bool _hasLoadedOnce = false;
  String? _errorMessage;

  List<YogaLearnerItemModel> _students = const [];
  YogaLearnersCounts _counts = const YogaLearnersCounts();

  YogaLearnersViewModel({YogaLearnersRepository? repository})
      : _repository = repository ?? YogaLearnersRepository();

  YogaStudentsTab get selectedTab => _selectedTab;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String? get errorMessage => _errorMessage;
  int get allCount => _counts.all;
  int get currentCount => _counts.current;

  String get sectionTitle => _selectedTab == YogaStudentsTab.all
      ? 'All students'
      : 'Current students';

  List<YogaLearnerItemModel> get filteredStudents {
    if (_searchQuery.trim().isEmpty) return _students;
    final q = _searchQuery.trim().toLowerCase();
    return _students
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.subtitle.toLowerCase().contains(q) ||
              s.activityText.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> fetchLearners({bool showLoader = true}) async {
    _errorMessage = null;
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getLearners(
        tab: _selectedTab.apiTab,
        onSuccess: (response) {
          _students = response.results;
          _counts = response.counts;
          _hasLoadedOnce = true;
          _errorMessage = null;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load students.';
          _students = const [];
          _hasLoadedOnce = true;
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load students.';
      _students = const [];
      _hasLoadedOnce = true;
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
    }
  }

  void setTab(YogaStudentsTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
    fetchLearners();
  }

  void onSearchChanged(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
