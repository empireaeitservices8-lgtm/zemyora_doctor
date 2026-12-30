class VerifyOtpRequestModel {
  final String phoneNumber;
  final String code;
  final String country;
  final String role;

  const VerifyOtpRequestModel({
    required this.phoneNumber,
    required this.code,
    this.country = 'IN',
    this.role = 'DOCTOR',
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'code': code,
        'country': country,
        'role': role,
      };
}

class VerifyOtpResponseModel {
  final String message;
  final String phoneNumber;
  final String? role;
  final String? roleLabel;
  final bool alreadyRegistered;
  final bool isApproved;
  final String? verificationStatus;
  final String? nextStep;
  final String? registerRoute;
  final String? homeRoute;
  final String? token;
  final String? accessToken;
  final String? refreshToken;

  const VerifyOtpResponseModel({
    required this.message,
    required this.phoneNumber,
    this.role,
    this.roleLabel,
    required this.alreadyRegistered,
    this.isApproved = false,
    this.verificationStatus,
    this.nextStep,
    this.registerRoute,
    this.homeRoute,
    this.token,
    this.accessToken,
    this.refreshToken,
  });

  String? get effectiveToken =>
      (token != null && token!.isNotEmpty) ? token : accessToken;

  bool get isYogaRole {
    final r = (role ?? '').toUpperCase();
    final next = (nextStep ?? '').toUpperCase();
    final reg = (registerRoute ?? '').toUpperCase();
    final home = (homeRoute ?? '').toUpperCase();
    return r.contains('YOGA') ||
        next.contains('YOGA') ||
        reg.contains('YOGA') ||
        home.contains('YOGA');
  }

  bool get isWellnessRole {
    final r = (role ?? '').toUpperCase();
    final next = (nextStep ?? '').toUpperCase();
    final reg = (registerRoute ?? '').toUpperCase();
    final home = (homeRoute ?? '').toUpperCase();
    return r.contains('WELLNESS') ||
        next.contains('WELLNESS') ||
        reg.contains('WELLNESS') ||
        home.contains('WELLNESS');
  }

  factory VerifyOtpResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return VerifyOtpResponseModel(
      message: json['message']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      role: json['role']?.toString(),
      roleLabel: json['role_label']?.toString(),
      alreadyRegistered: json['already_registered'] == true,
      isApproved: json['is_approved'] == true,
      verificationStatus: json['verification_status']?.toString(),
      nextStep: json['next_step']?.toString(),
      registerRoute: json['register_route']?.toString(),
      homeRoute: json['home_route']?.toString(),
      token: json['token']?.toString(),
      accessToken:
          json['access']?.toString() ?? json['access_token']?.toString(),
      refreshToken:
          json['refresh']?.toString() ?? json['refresh_token']?.toString(),
    );
  }
}
