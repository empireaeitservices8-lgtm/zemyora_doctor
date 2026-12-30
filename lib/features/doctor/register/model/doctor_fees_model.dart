class DoctorFeesRequestModel {
  final int videoFee;
  final int audioFee;
  final String currency;

  const DoctorFeesRequestModel({
    required this.videoFee,
    required this.audioFee,
    this.currency = 'INR',
  });

  Map<String, dynamic> toJson() => {
        'video_fee': videoFee,
        'audio_fee': audioFee,
      };
}

class DoctorFeesResponseModel {
  final String message;
  final int? id;
  final int? videoFee;
  final int? audioFee;
  final String currency;

  const DoctorFeesResponseModel({
    required this.message,
    this.id,
    this.videoFee,
    this.audioFee,
    required this.currency,
  });

  factory DoctorFeesResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return DoctorFeesResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      videoFee: json['video_fee'] is int
          ? json['video_fee'] as int
          : int.tryParse(json['video_fee']?.toString() ?? ''),
      audioFee: json['audio_fee'] is int
          ? json['audio_fee'] as int
          : int.tryParse(json['audio_fee']?.toString() ?? ''),
      currency: json['currency']?.toString() ?? 'INR',
    );
  }
}
