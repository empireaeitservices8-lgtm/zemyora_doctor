import 'package:intl/intl.dart';

class YogaLobbyModel {
  final int sessionId;
  final String title;
  final String startAtUtc;
  final int durationMinutes;
  final String status;
  final String? thumbnailUrl;
  final int waitingLearners;
  final int bookedCount;
  final int capacity;
  final int consentedCount;
  final bool allConsented;
  final bool canRecord;
  final String? roomId;

  const YogaLobbyModel({
    required this.sessionId,
    required this.title,
    required this.startAtUtc,
    required this.durationMinutes,
    required this.status,
    this.thumbnailUrl,
    required this.waitingLearners,
    required this.bookedCount,
    required this.capacity,
    required this.consentedCount,
    required this.allConsented,
    required this.canRecord,
    this.roomId,
  });

  factory YogaLobbyModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final thumb = map['thumbnail_url']?.toString().trim();
    final room = map['room_id']?.toString().trim();

    return YogaLobbyModel(
      sessionId: _asInt(map['session_id']),
      title: map['title']?.toString().trim() ?? '',
      startAtUtc: map['start_at_utc']?.toString().trim() ?? '',
      durationMinutes: _asInt(map['duration_minutes']),
      status: map['status']?.toString().trim().toUpperCase() ?? 'UPCOMING',
      thumbnailUrl: thumb != null && thumb.isNotEmpty ? thumb : null,
      waitingLearners: _asInt(map['waiting_learners']),
      bookedCount: _asInt(map['booked_count']),
      capacity: _asInt(map['capacity']),
      consentedCount: _asInt(map['consented_count']),
      allConsented: map['all_consented'] == true,
      canRecord: map['can_record'] == true,
      roomId: room != null && room.isNotEmpty ? room : null,
    );
  }

  String get formattedStartTime {
    if (startAtUtc.isEmpty) return '';
    final parsed = DateTime.tryParse(startAtUtc)?.toLocal();
    if (parsed == null) return '';
    final timeStr = DateFormat('h:mm a').format(parsed);
    final tz = parsed.timeZoneName;
    return tz.isNotEmpty ? '$timeStr $tz' : timeStr;
  }
}

class YogaStartLiveClassResponse {
  final String message;
  final int sessionId;
  final String provider;
  final String appId;
  final String channelName;
  final String roomId;
  final int uid;
  final String token;
  final int expiresInSeconds;
  final String status;
  final String? startedAt;

  const YogaStartLiveClassResponse({
    required this.message,
    required this.sessionId,
    required this.provider,
    required this.appId,
    required this.channelName,
    required this.roomId,
    required this.uid,
    required this.token,
    required this.expiresInSeconds,
    required this.status,
    this.startedAt,
  });

  factory YogaStartLiveClassResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final room = map['room_id']?.toString().trim() ?? '';
    final channel = map['channel_name']?.toString().trim() ?? '';
    final started = map['started_at']?.toString().trim();

    return YogaStartLiveClassResponse(
      message: map['message']?.toString().trim() ?? '',
      sessionId: _asInt(map['session_id']),
      provider: map['provider']?.toString().trim() ?? 'agora',
      appId: map['app_id']?.toString().trim() ?? '',
      channelName: channel.isNotEmpty ? channel : room,
      roomId: room.isNotEmpty ? room : channel,
      uid: _asInt(map['uid']),
      token: map['token']?.toString().trim() ?? '',
      expiresInSeconds: _asInt(map['expires_in_seconds']),
      status: map['status']?.toString().trim().toUpperCase() ?? 'LIVE',
      startedAt: started != null && started.isNotEmpty ? started : null,
    );
  }
}

class YogaRecordingResponse {
  final String message;
  final int sessionId;
  final bool isRecording;
  final String recordingStatus;

  const YogaRecordingResponse({
    required this.message,
    required this.sessionId,
    required this.isRecording,
    required this.recordingStatus,
  });

  factory YogaRecordingResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return YogaRecordingResponse(
      message: map['message']?.toString().trim() ?? '',
      sessionId: _asInt(map['session_id']),
      isRecording: map['is_recording'] == true,
      recordingStatus:
          map['recording_status']?.toString().trim().toUpperCase() ?? '',
    );
  }
}

class YogaEndSessionResponse {
  final String message;
  final int sessionId;
  final String title;
  final String status;
  final int bookedCount;
  final int attendedCount;
  final int durationMinutes;
  final String? startedAt;
  final String? endedAt;
  final String recordingStatus;
  final int? recordingAssetId;

  const YogaEndSessionResponse({
    required this.message,
    required this.sessionId,
    required this.title,
    required this.status,
    required this.bookedCount,
    required this.attendedCount,
    required this.durationMinutes,
    this.startedAt,
    this.endedAt,
    required this.recordingStatus,
    this.recordingAssetId,
  });

  factory YogaEndSessionResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final started = map['started_at']?.toString().trim();
    final ended = map['ended_at']?.toString().trim();
    final assetIdRaw = map['recording_asset_id'];

    return YogaEndSessionResponse(
      message: map['message']?.toString().trim() ?? '',
      sessionId: _asInt(map['session_id']),
      title: map['title']?.toString().trim() ?? '',
      status: map['status']?.toString().trim().toUpperCase() ?? 'COMPLETED',
      bookedCount: _asInt(map['booked_count']),
      attendedCount: _asInt(map['attended_count']),
      durationMinutes: _asInt(map['duration_minutes']),
      startedAt: started != null && started.isNotEmpty ? started : null,
      endedAt: ended != null && ended.isNotEmpty ? ended : null,
      recordingStatus:
          map['recording_status']?.toString().trim().toUpperCase() ?? '',
      recordingAssetId: assetIdRaw != null ? _asInt(assetIdRaw) : null,
    );
  }

  String get formattedDateLabel {
    final raw = endedAt ?? startedAt;
    if (raw == null || raw.isEmpty) {
      return DateFormat('d MMMM').format(DateTime.now());
    }
    final parsed = DateTime.tryParse(raw)?.toLocal();
    if (parsed == null) return DateFormat('d MMMM').format(DateTime.now());
    return DateFormat('d MMMM').format(parsed);
  }
}

class YogaConfirmRecordingResponse {
  final String message;
  final int sessionId;
  final int? recordingAssetId;
  final String recordingStatus;
  final String assetStatus;
  final bool instructorConfirmed;
  final bool participantConsentVerified;
  final String? fileUrl;

  const YogaConfirmRecordingResponse({
    required this.message,
    required this.sessionId,
    this.recordingAssetId,
    required this.recordingStatus,
    required this.assetStatus,
    required this.instructorConfirmed,
    required this.participantConsentVerified,
    this.fileUrl,
  });

  factory YogaConfirmRecordingResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final assetIdRaw = map['recording_asset_id'];
    final url = map['file_url']?.toString().trim();

    return YogaConfirmRecordingResponse(
      message: map['message']?.toString().trim() ?? '',
      sessionId: _asInt(map['session_id']),
      recordingAssetId: assetIdRaw != null ? _asInt(assetIdRaw) : null,
      recordingStatus:
          map['recording_status']?.toString().trim().toUpperCase() ?? '',
      assetStatus: map['asset_status']?.toString().trim().toUpperCase() ?? '',
      instructorConfirmed: map['instructor_confirmed'] == true,
      participantConsentVerified: map['participant_consent_verified'] == true,
      fileUrl: url != null && url.isNotEmpty ? url : null,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
