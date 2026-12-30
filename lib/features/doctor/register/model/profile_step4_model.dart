class ProfileStep4RequestModel {
  final String phoneNumber;
  final String country;
  final String countryOfPractice;
  final String additionalJurisdiction;
  final String internationalLicenceNumber;

  const ProfileStep4RequestModel({
    required this.phoneNumber,
    this.country = 'IN',
    required this.countryOfPractice,
    required this.additionalJurisdiction,
    required this.internationalLicenceNumber,
  });

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'country': country,
        'country_of_practice': countryOfPractice,
        'additional_jurisdiction': additionalJurisdiction,
        'international_licence_number': internationalLicenceNumber,
      };
}

class ProfileStep4ResponseModel {
  final String message;
  final int? id;
  final String? token;
  final bool alreadyRegistered;
  final bool isApproved;
  final String? nextStep;
  final String countryOfPractice;
  final String additionalJurisdiction;
  final String internationalLicenceNumber;
  final String? verificationStatus;

  const ProfileStep4ResponseModel({
    required this.message,
    this.id,
    this.token,
    required this.alreadyRegistered,
    this.isApproved = false,
    this.nextStep,
    required this.countryOfPractice,
    required this.additionalJurisdiction,
    required this.internationalLicenceNumber,
    this.verificationStatus,
  });

  bool get isPendingApproval =>
      !isApproved || (verificationStatus?.toUpperCase() == 'PENDING');

  factory ProfileStep4ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return ProfileStep4ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      token: json['token']?.toString(),
      alreadyRegistered: json['already_registered'] == true,
      isApproved: json['is_approved'] == true,
      nextStep: json['next_step']?.toString(),
      countryOfPractice: json['country_of_practice']?.toString() ?? '',
      additionalJurisdiction: json['additional_jurisdiction']?.toString() ?? '',
      internationalLicenceNumber:
          json['international_licence_number']?.toString() ?? '',
      verificationStatus: json['verification_status']?.toString(),
    );
  }
}
