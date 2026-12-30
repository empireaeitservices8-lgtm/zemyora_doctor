import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/live_class/model/yoga_lobby_model.dart';
import 'package:zemyora_doctor/features/yoga/live_class/repository/yoga_live_class_repository.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view/yoga_live_class_screen.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view_model/yoga_live_class_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaClassLobbyParams {
  final int sessionId;
  final String title;
  final String timeLabel;
  final int waitingCount;
  final int consentedCount;

  const YogaClassLobbyParams({
    this.sessionId = 0,
    this.title = '',
    this.timeLabel = '',
    this.waitingCount = 0,
    this.consentedCount = 0,
  });
}

class YogaClassLobbyViewModel extends ViewModel {
  static const int _pollDurationMs = 5000;
  static const int _tickMs = 50;

  final YogaClassLobbyParams params;
  final YogaLiveClassRepository _repository;

  YogaLobbyModel? _lobby;
  String? _errorMessage;
  bool _cameraEnabled = true;
  bool _micEnabled = true;
  bool _isSyncing = false;
  bool _isStarting = false;
  bool _isDisposed = false;

  Timer? _progressTimer;
  int _elapsedMs = 0;

  YogaClassLobbyViewModel({
    required this.params,
    YogaLiveClassRepository? repository,
  }) : _repository = repository ?? YogaLiveClassRepository();

  YogaLobbyModel? get lobby => _lobby;
  String? get errorMessage => _errorMessage;
  bool get cameraEnabled => _cameraEnabled;
  bool get micEnabled => _micEnabled;
  bool get isSyncing => _isSyncing;
  bool get isStarting => _isStarting;

  double get pollProgress => (_elapsedMs / _pollDurationMs).clamp(0.0, 1.0);

  int get secondsRemaining {
    final rem = ((_pollDurationMs - _elapsedMs) / 1000).ceil();
    return rem.clamp(1, 5);
  }

  int get sessionId => _lobby?.sessionId ?? params.sessionId;
  String get title => _lobby?.title ?? params.title;
  String get timeLabel {
    final formatted = _lobby?.formattedStartTime ?? '';
    return formatted.isNotEmpty ? formatted : params.timeLabel;
  }

  int get waitingLearners => _lobby?.waitingLearners ?? params.waitingCount;
  int get bookedCount => _lobby?.bookedCount ?? params.waitingCount;
  int get capacity => _lobby?.capacity ?? 0;
  int get consentedCount => _lobby?.consentedCount ?? params.consentedCount;
  bool get allConsented => _lobby?.allConsented ?? false;
  bool get canRecord => _lobby?.canRecord ?? false;
  String? get roomId => _lobby?.roomId;
  String? get thumbnailUrl => _lobby?.thumbnailUrl;

  String get subtitle {
    if (title.isNotEmpty && timeLabel.isNotEmpty) {
      return '$title • $timeLabel';
    }
    return title.isNotEmpty ? title : timeLabel;
  }

  String get mediaStatusLine {
    if (_cameraEnabled && _micEnabled) {
      return 'Both enabled • Check before joining';
    }
    if (_cameraEnabled) return 'Camera only • Microphone muted';
    if (_micEnabled) return 'Microphone only • Camera off';
    return 'Camera and microphone off';
  }

  String get waitingSubtitle {
    final learnerWord = waitingLearners == 1 ? 'learner' : 'learners';
    if (bookedCount > 0) {
      return '$waitingLearners of $bookedCount booked $learnerWord in lobby';
    }
    return '$waitingLearners $learnerWord joined lobby';
  }

  String get consentSubtitle {
    final total = bookedCount > 0 ? bookedCount : waitingLearners;
    final statusMsg = canRecord
        ? 'You can enable recording during the class.'
        : 'Recording is unavailable until consent is complete.';
    return '$consentedCount of $total participants consented. $statusMsg';
  }

  void startPolling() {
    if (_isDisposed || params.sessionId <= 0) return;
    fetchLobby(isInitial: true);
    _startProgressCycle();
  }

  void _startProgressCycle() {
    _progressTimer?.cancel();
    _elapsedMs = 0;

    _progressTimer = Timer.periodic(
      const Duration(milliseconds: _tickMs),
      (timer) {
        if (_isDisposed) {
          timer.cancel();
          return;
        }
        if (_isSyncing) return;

        _elapsedMs += _tickMs;
        if (_elapsedMs >= _pollDurationMs) {
          _elapsedMs = 0;
          fetchLobby(isInitial: false);
        }
        _safeNotify();
      },
    );
  }

  void stopPolling() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  Future<void> fetchLobby({bool isInitial = false}) async {
    if (_isDisposed || _isSyncing || params.sessionId <= 0) return;

    _isSyncing = true;
    if (isInitial) {
      isLoading = true;
    } else {
      _safeNotify();
    }

    try {
      await _repository.getSessionLobby(
        sessionId: params.sessionId,
        onSuccess: (response) {
          if (_isDisposed) return;
          _lobby = response;
          _errorMessage = null;
        },
        onError: (error) {
          if (_isDisposed) return;
          _errorMessage = error.message ?? 'Unable to load lobby status.';
        },
      );
    } catch (_) {
      if (!_isDisposed) {
        _errorMessage = 'Unable to load lobby status.';
      }
    } finally {
      _isSyncing = false;
      _elapsedMs = 0;
      if (!_isDisposed) {
        if (isInitial) {
          isLoading = false;
        } else {
          _safeNotify();
        }
      }
    }
  }

  void toggleCamera() {
    _cameraEnabled = !_cameraEnabled;
    _safeNotify();
  }

  void toggleMic() {
    _micEnabled = !_micEnabled;
    _safeNotify();
  }

  Future<void> startLiveClass(BuildContext context) async {
    if (_isStarting || sessionId <= 0) return;

    _isStarting = true;
    _safeNotify();

    try {
      await _repository.startLiveClass(
        sessionId: sessionId,
        onSuccess: (response) {
          stopPolling();
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          if (context.mounted) {
            Navigator.pushReplacementNamed(
              context,
              YogaLiveClassScreen.routeName,
              arguments: YogaLiveClassParams(
                sessionId: response.sessionId > 0
                    ? response.sessionId
                    : sessionId,
                title: title,
                participantCount: waitingLearners,
                capacity: capacity,
                initialCameraOn: _cameraEnabled,
                initialMicOn: _micEnabled,
                canRecord: canRecord,
                appId: response.appId,
                channelName: response.channelName,
                roomId: response.roomId,
                uid: response.uid,
                token: response.token,
              ),
            );
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to start live class.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to start live class.', isError: true);
    } finally {
      _isStarting = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    stopPolling();
    super.dispose();
  }
}
