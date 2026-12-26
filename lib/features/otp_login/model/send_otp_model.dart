class SendOtpRequestModel {
  final String phoneNumber;
  final String country;

  const SendOtpRequestModel({
    required this.phoneNumber,
    this.country = 'IN',
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'country': country,
      };
}

class SendOtpResponseModel {
  final String message;
  final String phoneNumber;
  final bool alreadyRegistered;
  final String? otp;

  const SendOtpResponseModel({
    required this.message,
    required this.phoneNumber,
    required this.alreadyRegistered,
    this.otp,
  });

  factory SendOtpResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return SendOtpResponseModel(
      message: json['message']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      alreadyRegistered: json['already_registered'] == true,
      otp: json['otp']?.toString(),
    );
  }
}
