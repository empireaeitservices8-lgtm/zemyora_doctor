import 'package:zemyora_doctor/features/yoga/home/model/yoga_home_model.dart';
import 'package:zemyora_doctor/features/yoga/home/repository/yoga_home_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class YogaHomeViewModel extends ViewModel {
  final YogaHomeRepository _repository;

  YogaHomeResponseModel? _dashboard;
  String? _errorMessage;

  YogaHomeViewModel({YogaHomeRepository? repository})
      : _repository = repository ?? YogaHomeRepository();

  YogaHomeResponseModel? get dashboard => _dashboard;
  String? get errorMessage => _errorMessage;

  String get instructorName => _dashboard?.fullName ?? '';
  String? get profilePhotoUrl => _dashboard?.profilePhotoUrl;
  int get upcomingCount => _dashboard?.todayClasses.upcoming ?? 0;
  int get bookingsCount => _dashboard?.todayClasses.bookings ?? 0;
  int get completedCount => _dashboard?.todayClasses.completed ?? 0;
  YogaHomeSessionModel? get nextSession => _dashboard?.nextLiveSession;
  List<YogaHomeSessionModel> get upcomingToday =>
      _dashboard?.upcomingToday ?? const [];

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  Future<void> fetchHome() async {
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getYogaHome(
        onSuccess: (response) {
          _dashboard = response;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load dashboard.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
