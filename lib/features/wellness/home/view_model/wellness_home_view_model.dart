import 'package:zemyora_doctor/features/wellness/home/model/wellness_home_model.dart';
import 'package:zemyora_doctor/features/wellness/home/repository/wellness_home_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessHomeViewModel extends ViewModel {
  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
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

  final WellnessHomeRepository _repository;

  WellnessHomeModel? _homeData;

  WellnessHomeViewModel({WellnessHomeRepository? repository})
      : _repository = repository ?? WellnessHomeRepository();

  WellnessHomeModel? get homeData => _homeData;

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String get coachName {
    final full = _homeData?.fullName.trim() ?? '';
    if (full.isEmpty) return 'Coach';
    return full.split(' ').first;
  }

  String? get profilePhotoUrl => _homeData?.profilePhotoUrl;

  bool get hasUnreadNotifications =>
      (_homeData?.unreadNotifications ?? 0) > 0;

  int get totalCheckIns => _homeData?.thisWeekCheckins?.total ?? 0;
  int get pendingCheckIns => _homeData?.thisWeekCheckins?.pending ?? 0;
  int get reviewedCheckIns => _homeData?.thisWeekCheckins?.reviewed ?? 0;

  String get weekDateRange {
    final startRaw = _homeData?.thisWeekCheckins?.startDate ?? '';
    final endRaw = _homeData?.thisWeekCheckins?.endDate ?? '';
    final start = DateTime.tryParse(startRaw);
    final end = DateTime.tryParse(endRaw);
    if (start != null && end != null) {
      return '${start.day} ${_fullMonths[start.month - 1]} – ${end.day} ${_fullMonths[end.month - 1]}';
    }
    return '';
  }

  WellnessCheckinReadyModel? get checkinReadyToReview =>
      _homeData?.checkinReadyToReview;

  List<WellnessUpcomingCheckinModel> get upcomingCheckIns =>
      _homeData?.upcomingCheckins ?? const [];

  String formatSubmittedLabel(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'Submitted';
    final dt = DateTime.tryParse(isoDate)?.toLocal();
    if (dt == null) return 'Submitted';
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Submitted today';
    }
    return 'Submitted ${dt.day} ${_shortMonths[dt.month - 1]}';
  }

  String formatDueBadge(String rawDate) {
    final dt = DateTime.tryParse(rawDate);
    if (dt == null) return rawDate;
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Today';
    }
    return '${dt.day} ${_shortMonths[dt.month - 1]}';
  }

  Future<void> fetchHome({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getHome(
        onSuccess: (response) {
          _homeData = response;
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load dashboard.',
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
}
