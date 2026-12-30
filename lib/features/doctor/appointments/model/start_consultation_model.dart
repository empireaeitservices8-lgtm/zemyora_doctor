import 'package:zemyora_doctor/features/doctor/appointments/model/appointment_detail_model.dart';

class StartConsultationRequestModel {
  final String mode;

  const StartConsultationRequestModel({
    required this.mode,
  });

  Map<String, dynamic> toJson() => {
        'mode': mode,
      };
}

class StartConsultationResponseModel {
  final String message;
  final int? sessionId;
  final String provider;
  final String channelName;
  final String roomId;
  final int uid;
  final String token;
  final String? appId;
  final String mode;
  final String status;
  final AppointmentDetailPatientModel? patient;

  const StartConsultationResponseModel({
    required this.message,
    this.sessionId,
    this.provider = 'agora',
    this.channelName = '',
    required this.roomId,
    this.uid = 0,
    required this.token,
    this.appId,
    required this.mode,
    required this.status,
    this.patient,
  });

  String get effectiveChannelName =>
      channelName.trim().isNotEmpty ? channelName.trim() : roomId.trim();

  factory StartConsultationResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final parsedChannel = json['channel_name']?.toString() ?? '';
    final parsedRoom = json['room_id']?.toString() ?? '';
    return StartConsultationResponseModel(
      message: json['message']?.toString() ?? '',
      sessionId: json['session_id'] is int
          ? json['session_id'] as int
          : int.tryParse(json['session_id']?.toString() ?? ''),
      provider: json['provider']?.toString() ?? 'agora',
      channelName: parsedChannel.isNotEmpty ? parsedChannel : parsedRoom,
      roomId: parsedRoom.isNotEmpty ? parsedRoom : parsedChannel,
      uid: json['uid'] is int
          ? json['uid'] as int
          : int.tryParse(json['uid']?.toString() ?? '') ?? 0,
      token: json['token']?.toString() ?? '',
      appId: json['app_id']?.toString(),
      mode: json['mode']?.toString() ?? 'VIDEO',
      status: json['status']?.toString() ?? 'LIVE',
      patient: json['patient'] is Map
          ? AppointmentDetailPatientModel.fromJson(json['patient'] as Map)
          : null,
    );
  }
}
