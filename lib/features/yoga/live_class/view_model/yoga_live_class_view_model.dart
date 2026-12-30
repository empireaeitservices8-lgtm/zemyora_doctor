import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/live_class/repository/yoga_live_class_repository.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_completed_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_completed_session_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/services/agora_call_service.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaLiveClassParams {
  final int sessionId;
  final String title;
  final int participantCount;
  final int capacity;
  final bool initialCameraOn;
  final bool initialMicOn;
  final bool canRecord;
  final String appId;
  final String channelName;
  final String roomId;
  final int uid;
  final String token;

  const YogaLiveClassParams({
    this.sessionId = 0,
    this.title = '',
    this.participantCount = 0,
    this.capacity = 0,
    this.initialCameraOn = true,
    this.initialMicOn = true,
    this.canRecord = false,
    this.appId = '',
    this.channelName = '',
    this.roomId = '',
    this.uid = 0,
    this.token = '',
  });
}

class YogaLiveClassViewModel extends ViewModel {
  final YogaLiveClassParams params;
  final YogaLiveClassRepository _repository;
  final AgoraCallService _agoraService = AgoraCallService();

  bool _isMuted = false;
  bool _isCameraOn = true;
  bool _isRecording = false;
  bool _isTogglingRecording = false;
  bool _isEnding = false;
  bool _isAgoraConnected = false;
  bool _isConnecting = true;
  String? _agoraError;
  bool _isDisposed = false;

  int _elapsedSeconds = 0;
  Timer? _timer;

  final List<int> _remoteUids = [];

  YogaLiveClassViewModel({
    required this.params,
    YogaLiveClassRepository? repository,
  }) : _repository = repository ?? YogaLiveClassRepository() {
    _isCameraOn = params.initialCameraOn;
    _isMuted = !params.initialMicOn;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isDisposed) return;
      _elapsedSeconds++;
      _safeNotify();
    });
    _initAgora();
  }

  RtcEngine? get agoraEngine => _agoraService.engine;
  String get resolvedChannelId =>
      params.channelName.isNotEmpty ? params.channelName : params.roomId;

  bool get isMuted => _isMuted;
  bool get isCameraOn => _isCameraOn;
  bool get isRecording => _isRecording;
  bool get isEnding => _isEnding;
  bool get isAgoraConnected => _isAgoraConnected;
  bool get isConnecting => _isConnecting;
  String? get agoraError => _agoraError;
  List<int> get remoteUids => List.unmodifiable(_remoteUids);

  int get activeParticipantCount =>
      _remoteUids.isNotEmpty ? _remoteUids.length : params.participantCount;

  String get signalStatusLabel {
    if (_isConnecting) return 'Connecting...';
    if (_agoraError != null) return 'Reconnecting';
    return _isAgoraConnected ? 'Good signal' : 'Live';
  }

  String get formattedTimer {
    final hours = (_elapsedSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((_elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  Future<void> _initAgora() async {
    if (_isDisposed) return;
    _isConnecting = true;
    _agoraError = null;
    _safeNotify();

    final joined = await _agoraService.initializeAndJoin(
      channelId: resolvedChannelId,
      token: params.token,
      uid: params.uid,
      appIdOverride: params.appId.isNotEmpty ? params.appId : null,
      isAudioOnly: false,
      onJoinSuccess: (connection, elapsed) {
        if (_isDisposed) return;
        _isAgoraConnected = true;
        _isConnecting = false;
        _agoraError = null;
        _safeNotify();
      },
      onRemoteUserJoined: (connection, remoteUid, elapsed) {
        if (_isDisposed) return;
        if (!_remoteUids.contains(remoteUid)) {
          _remoteUids.add(remoteUid);
          _safeNotify();
        }
      },
      onRemoteUserOffline: (connection, remoteUid, reason) {
        if (_isDisposed) return;
        _remoteUids.remove(remoteUid);
        _safeNotify();
      },
      onError: (err, msg) {
        if (_isDisposed) return;
        _agoraError = msg.isNotEmpty ? msg : err.name;
        _isConnecting = false;
        _safeNotify();
      },
    );

    if (_isDisposed) return;

    if (joined) {
      await _agoraService.setMuted(_isMuted);
      await _agoraService.setCameraEnabled(_isCameraOn);
      await _agoraService.setSpeakerphoneOn(true);
    } else {
      _isConnecting = false;
      _agoraError = 'Unable to connect to live video.';
    }
    _safeNotify();
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _agoraService.setMuted(_isMuted);
    _safeNotify();
  }

  Future<void> toggleCamera() async {
    _isCameraOn = !_isCameraOn;
    await _agoraService.setCameraEnabled(_isCameraOn);
    _safeNotify();
  }

  Future<void> switchCamera() async {
    if (!_isCameraOn) return;
    await _agoraService.switchCamera();
  }

  Future<void> toggleRecording() async {
    if (_isTogglingRecording || params.sessionId <= 0) return;

    _isTogglingRecording = true;
    final targetState = !_isRecording;

    try {
      await _repository.toggleSessionRecording(
        sessionId: params.sessionId,
        isRecording: targetState,
        onSuccess: (response) {
          if (_isDisposed) return;
          _isRecording = response.isRecording;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : (_isRecording ? 'Recording started.' : 'Recording stopped.'),
          );
          _safeNotify();
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to update recording.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to update recording.', isError: true);
    } finally {
      _isTogglingRecording = false;
    }
  }

  Future<void> endSession(BuildContext context) async {
    if (_isEnding || params.sessionId <= 0) return;

    _isEnding = true;
    _safeNotify();

    try {
      await _repository.endLiveClass(
        sessionId: params.sessionId,
        onSuccess: (response) async {
          _timer?.cancel();
          await _agoraService.dispose();
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Session completed successfully.',
          );
          if (!context.mounted) return;
          final durationMins = response.durationMinutes > 0
              ? response.durationMinutes
              : (_elapsedSeconds ~/ 60).clamp(1, 999);
          Navigator.pushReplacementNamed(
            context,
            YogaCompletedSessionScreen.routeName,
            arguments: YogaCompletedSessionParams(
              id: response.sessionId > 0
                  ? response.sessionId
                  : params.sessionId,
              title: response.title.isNotEmpty ? response.title : params.title,
              dateLabel: response.formattedDateLabel,
              bookedCount: response.bookedCount,
              attendedCount: response.attendedCount,
              durationLabel: '${durationMins}m',
              recordingStatus: response.recordingStatus,
            ),
          );
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to end session.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to end session.', isError: true);
    } finally {
      _isEnding = false;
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
    _timer?.cancel();
    _agoraService.dispose();
    super.dispose();
  }
}
