import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/repository/yoga_sessions_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

export 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart'
    show YogaSessionModel, YogaSessionTab;

class YogaSessionsViewModel extends ViewModel {
  final YogaSessionsRepository _repository;

  DateTime _selectedDate = DateTime.now();
  late DateTime _weekStart;
  YogaSessionTab _selectedTab = YogaSessionTab.upcoming;

  List<YogaSessionModel> _sessions = const [];
  Set<String> _datesWithSessions = const {};
  String? _errorMessage;
  bool _hasLoadedOnce = false;

  YogaSessionsViewModel({YogaSessionsRepository? repository})
      : _repository = repository ?? YogaSessionsRepository() {
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _weekStart = _startOfWeek(_selectedDate);
  }

  DateTime _startOfWeek(DateTime date) {
    final diff = date.weekday - DateTime.monday;
    return DateTime(date.year, date.month, date.day - diff);
  }

  DateTime get selectedDate => _selectedDate;
  YogaSessionTab get selectedTab => _selectedTab;
  List<YogaSessionModel> get sessions => _sessions;
  String? get errorMessage => _errorMessage;
  bool get hasLoadedOnce => _hasLoadedOnce;

  List<DateTime> get weekDays =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  String get monthYearLabel => DateFormat('MMMM yyyy').format(_selectedDate);

  String get selectedDateHeading =>
      DateFormat('EEEE, d MMMM').format(_selectedDate);

  String get _statusParam => switch (_selectedTab) {
        YogaSessionTab.upcoming => 'UPCOMING',
        YogaSessionTab.completed => 'COMPLETED',
        YogaSessionTab.cancelled => 'CANCELLED',
      };

  String get _dateParam => DateFormat('yyyy-MM-dd').format(_selectedDate);

  String get _monthParam => DateFormat('yyyy-MM').format(_selectedDate);

  bool hasDotForDate(DateTime date) {
    final formatted = DateFormat('yyyy-MM-dd').format(date);
    return _datesWithSessions.contains(formatted);
  }

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> fetchSessions({bool showLoader = true}) async {
    _errorMessage = null;
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getYogaSessions(
        status: _statusParam,
        date: _dateParam,
        month: _monthParam,
        onSuccess: (response) {
          _sessions = response.results;
          _datesWithSessions = response.datesWithSessions.toSet();
          _hasLoadedOnce = true;
          _errorMessage = null;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load sessions.';
          _sessions = const [];
          _hasLoadedOnce = true;
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load sessions.';
      _sessions = const [];
      _hasLoadedOnce = true;
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
    }
  }

  void selectDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (isSameDay(_selectedDate, normalized)) return;
    _selectedDate = normalized;
    notifyListeners();
    fetchSessions();
  }

  void previousWeek() {
    _weekStart = _weekStart.subtract(const Duration(days: 7));
    _selectedDate = _weekStart;
    notifyListeners();
    fetchSessions();
  }

  void nextWeek() {
    _weekStart = _weekStart.add(const Duration(days: 7));
    _selectedDate = _weekStart;
    notifyListeners();
    fetchSessions();
  }

  void setTab(YogaSessionTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
    fetchSessions();
  }
}
