import 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/repository/yoga_sessions_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class YogaSessionDetailsParams {
  final int id;
  final String title;
  final String dateShort;
  final String dateFull;
  final String timeRange;
  final String level;
  final String format;
  final int bookedCount;
  final int capacity;
  final int fee;

  const YogaSessionDetailsParams({
    this.id = 0,
    this.title = '',
    this.dateShort = '',
    this.dateFull = '',
    this.timeRange = '',
    this.level = '',
    this.format = '',
    this.bookedCount = 0,
    this.capacity = 0,
    this.fee = 0,
  });
}

class YogaSessionDetailsViewModel extends ViewModel {
  final YogaSessionDetailsParams params;
  final YogaSessionsRepository _repository;

  YogaSessionModel? _detail;
  String? _errorMessage;

  YogaSessionDetailsViewModel({
    required this.params,
    YogaSessionsRepository? repository,
  }) : _repository = repository ?? YogaSessionsRepository();

  YogaSessionModel? get detail => _detail;
  String? get errorMessage => _errorMessage;

  int get sessionId => _detail?.id ?? params.id;
  String get title => _detail?.title ?? params.title;
  String get description => _detail?.description ?? '';
  String get category => _detail?.category ?? '';
  String get level => _detail?.level ?? params.level;
  String get format => _detail?.sessionFormat ?? params.format;
  String get timeRange => _detail?.timeRange ?? params.timeRange;
  String get dateShort => _detail?.dateShort ?? params.dateShort;
  String get dateFull => _detail?.dateFull ?? params.dateFull;
  int get bookedCount => _detail?.bookedCount ?? params.bookedCount;
  int get capacity => _detail?.capacity ?? params.capacity;
  int get spotsLeft =>
      _detail?.spotsLeft ?? (capacity - bookedCount).clamp(0, capacity);
  bool get canStart => _detail?.canStart ?? false;
  String? get thumbnailUrl => _detail?.thumbnailUrl;
  String get status => _detail?.status ?? 'UPCOMING';
  String get cancellationReason => _detail?.cancellationReason ?? '';
  bool get isCancelled => status.toUpperCase() == 'CANCELLED';

  String get subtitle {
    if (isCancelled) {
      return dateShort.isNotEmpty ? '$dateShort • Cancelled' : 'Cancelled';
    }
    return dateShort.isNotEmpty
        ? '$dateShort • Confirmed bookings'
        : 'Confirmed bookings';
  }

  String get participantsSubtitle =>
      '$bookedCount of $capacity booked • confirmed';

  String get feeSubtitle {
    final symbol = _detail?.currencySymbol ?? '₹';
    final feeStr = _detail?.formattedFee ?? params.fee.toString();
    return '$symbol$feeStr per learner • $spotsLeft ${spotsLeft == 1 ? 'spot' : 'spots'} left';
  }

  Future<void> fetchSessionDetails({bool showLoader = true}) async {
    if (params.id <= 0) return;

    _errorMessage = null;
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getYogaSessionDetail(
        id: params.id,
        onSuccess: (response) {
          _detail = response;
          _errorMessage = null;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load session details.';
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load session details.';
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
    }
  }
}
