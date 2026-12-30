import 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/repository/yoga_sessions_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class YogaParticipantsParams {
  final int sessionId;
  final String sessionTitle;
  final int bookedCount;
  final int capacity;

  const YogaParticipantsParams({
    this.sessionId = 0,
    this.sessionTitle = '',
    this.bookedCount = 0,
    this.capacity = 0,
  });
}

class YogaParticipantsViewModel extends ViewModel {
  final YogaParticipantsParams params;
  final YogaSessionsRepository _repository;

  YogaSessionParticipantsResponse? _data;
  String? _errorMessage;

  YogaParticipantsViewModel({
    required this.params,
    YogaSessionsRepository? repository,
  }) : _repository = repository ?? YogaSessionsRepository();

  YogaSessionParticipantsResponse? get data => _data;
  String? get errorMessage => _errorMessage;

  String get sessionTitle => _data?.title ?? params.sessionTitle;
  int get bookedCount => _data?.bookedCount ?? params.bookedCount;
  int get capacity => _data?.capacity ?? params.capacity;
  int get spotsLeft =>
      _data?.spotsLeft ?? (capacity - bookedCount).clamp(0, capacity);

  List<YogaParticipantModel> get participants =>
      _data?.participants ?? const [];

  String get subtitle {
    final prefix = sessionTitle.isNotEmpty ? '$sessionTitle • ' : '';
    return '$prefix$bookedCount / $capacity booked';
  }

  double get bookingProgress =>
      capacity > 0 ? (bookedCount / capacity).clamp(0.0, 1.0) : 0.0;

  Future<void> fetchParticipants({bool showLoader = true}) async {
    if (params.sessionId <= 0) return;

    _errorMessage = null;
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getYogaSessionParticipants(
        sessionId: params.sessionId,
        onSuccess: (response) {
          _data = response;
          _errorMessage = null;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load participants.';
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load participants.';
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
    }
  }
}
