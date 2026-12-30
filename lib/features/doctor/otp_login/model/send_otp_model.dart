class SendOtpRequestModel {
  final String phoneNumber;
  final String country;
  final String role;

  const SendOtpRequestModel({
    required this.phoneNumber,
    this.country = 'IN',
    this.role = 'DOCTOR',
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'country': country,
        'role': role,
      };
}

class SendOtpResponseModel {
  final String message;
  final String phoneNumber;
  final String? role;
  final String? roleLabel;
  final bool alreadyRegistered;
  final bool isApproved;
  final String? verificationStatus;
  final String? nextStep;
  final String? otp;

  const SendOtpResponseModel({
    required this.message,
    required this.phoneNumber,
    this.role,
    this.roleLabel,
    required this.alreadyRegistered,
    this.isApproved = false,
    this.verificationStatus,
    this.nextStep,
    this.otp,
  });

  factory SendOtpResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return SendOtpResponseModel(
      message: json['message']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      role: json['role']?.toString(),
      roleLabel: json['role_label']?.toString(),
      alreadyRegistered: json['already_registered'] == true,
      isApproved: json['is_approved'] == true,
      verificationStatus: json['verification_status']?.toString(),
      nextStep: json['next_step']?.toString(),
      otp: json['otp']?.toString(),
    );
  }
}
