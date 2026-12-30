import 'package:zemyora_doctor/features/wellness/plans/model/wellness_plan_requests_model.dart';
import 'package:zemyora_doctor/features/wellness/plans/repository/wellness_plans_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessPlanRequestItem {
  final int id;
  final int clientId;
  final String clientName;
  final String initials;
  final String requestedLabel;
  final String badgeLabel;
  final String goalTitle;
  final String focusLabel;

  const WellnessPlanRequestItem({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.initials,
    required this.requestedLabel,
    required this.badgeLabel,
    required this.goalTitle,
    required this.focusLabel,
  });
}

class WellnessPlanRequestsViewModel extends ViewModel {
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

  final WellnessPlansRepository _repository;
  final List<WellnessPlanRequestItem> _requests = [];

  WellnessPlanRequestsViewModel({WellnessPlansRepository? repository})
      : _repository = repository ?? WellnessPlansRepository();

  List<WellnessPlanRequestItem> get requests => List.unmodifiable(_requests);

  String _formatRequestedAt(String isoDate) {
    final dt = DateTime.tryParse(isoDate)?.toLocal();
    if (dt == null) return 'Requested';
    final now = DateTime.now();
    final datePart = '${dt.day} ${_shortMonths[dt.month - 1]}';
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Requested today • $datePart';
    }
    return 'Requested $datePart';
  }

  String _formatStatusBadge(String status) {
    final clean = status.trim();
    if (clean.isEmpty) return 'New';
    return clean[0].toUpperCase() + clean.substring(1).toLowerCase();
  }

  WellnessPlanRequestItem _mapItem(WellnessPlanRequestApiItem item) {
    return WellnessPlanRequestItem(
      id: item.id,
      clientId: item.clientId,
      clientName: item.clientName,
      initials: item.initials,
      requestedLabel: _formatRequestedAt(item.requestedAt),
      badgeLabel: _formatStatusBadge(item.status),
      goalTitle: item.wellnessGoal,
      focusLabel: item.focusSummary,
    );
  }

  Future<void> fetchPlanRequests({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getPlanRequests(
        onSuccess: (response) {
          _requests
            ..clear()
            ..addAll(response.results.map(_mapItem));
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load plan requests.',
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
