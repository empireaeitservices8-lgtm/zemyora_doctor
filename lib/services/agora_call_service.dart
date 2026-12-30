import 'dart:developer' as developer;

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zemyora_doctor/config/agora_config.dart';

class AgoraCallService {
  RtcEngine? _engine;
  bool _isInitialized = false;
  String _channelId = '';

  RtcEngine? get engine => _engine;
  bool get isInitialized => _isInitialized;
  String get channelId => _channelId;

  Future<bool> requestPermissions({required bool isAudioOnly}) async {
    final permissions = <Permission>[
      Permission.microphone,
      if (!isAudioOnly) Permission.camera,
    ];
    final statuses = await permissions.request();
    final micGranted = statuses[Permission.microphone]?.isGranted ?? false;
    final camGranted =
        isAudioOnly || (statuses[Permission.camera]?.isGranted ?? false);
    return micGranted && camGranted;
  }

  Future<bool> initializeAndJoin({
    required String channelId,
    required String token,
    int uid = 0,
    String? appIdOverride,
    bool isAudioOnly = false,
    void Function(RtcConnection connection, int elapsed)? onJoinSuccess,
    void Function(RtcConnection connection, int remoteUid, int elapsed)?
        onRemoteUserJoined,
    void Function(
      RtcConnection connection,
      int remoteUid,
      UserOfflineReasonType reason,
    )? onRemoteUserOffline,
    void Function(ErrorCodeType err, String msg)? onError,
  }) async {
    final resolvedAppId = AgoraConfig.isValidAppId(appIdOverride)
        ? appIdOverride!.trim()
        : AgoraConfig.appId;

    if (!AgoraConfig.isValidAppId(resolvedAppId)) {
      developer.log(
        'Agora App ID is not configured. Set AgoraConfig.appId or return app_id from /start/.',
        name: 'AGORA',
      );
      return false;
    }

    if (channelId.trim().isEmpty) {
      developer.log('Agora channelId (room_id) is empty.', name: 'AGORA');
      return false;
    }

    final granted = await requestPermissions(isAudioOnly: isAudioOnly);
    if (!granted) {
      developer.log('Camera/Microphone permissions denied.', name: 'AGORA');
      return false;
    }

    try {
      final engine = createAgoraRtcEngine();
      await engine.initialize(
        RtcEngineContext(
          appId: resolvedAppId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            developer.log(
              'Joined Agora channel: ${connection.channelId}',
              name: 'AGORA',
            );
            onJoinSuccess?.call(connection, elapsed);
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            developer.log(
              'Remote user joined: $remoteUid',
              name: 'AGORA',
            );
            onRemoteUserJoined?.call(connection, remoteUid, elapsed);
          },
          onUserOffline: (connection, remoteUid, reason) {
            developer.log(
              'Remote user offline: $remoteUid ($reason)',
              name: 'AGORA',
            );
            onRemoteUserOffline?.call(connection, remoteUid, reason);
          },
          onError: (err, msg) {
            developer.log('Agora error [$err]: $msg', name: 'AGORA');
            onError?.call(err, msg);
          },
        ),
      );

      await engine.enableAudio();
      if (!isAudioOnly) {
        await engine.enableVideo();
        await engine.startPreview();
      } else {
        await engine.disableVideo();
      }

      _engine = engine;
      _channelId = channelId;
      _isInitialized = true;

      await engine.joinChannel(
        token: token,
        channelId: channelId,
        uid: uid,
        options: ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishCameraTrack: !isAudioOnly,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: !isAudioOnly,
        ),
      );

      return true;
    } catch (e) {
      developer.log('Failed to initialize Agora: $e', name: 'AGORA');
      return false;
    }
  }

  Future<void> setMuted(bool muted) async {
    await _engine?.muteLocalAudioStream(muted);
  }

  Future<void> setCameraEnabled(bool enabled) async {
    await _engine?.muteLocalVideoStream(!enabled);
    await _engine?.enableLocalVideo(enabled);
  }

  Future<void> setSpeakerphoneOn(bool enabled) async {
    await _engine?.setEnableSpeakerphone(enabled);
  }

  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  Future<void> dispose() async {
    try {
      if (_engine != null) {
        await _engine!.leaveChannel();
        await _engine!.release();
      }
    } catch (e) {
      developer.log('Error releasing Agora engine: $e', name: 'AGORA');
    } finally {
      _engine = null;
      _isInitialized = false;
      _channelId = '';
    }
  }
}
