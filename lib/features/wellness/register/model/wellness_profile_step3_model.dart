import 'package:dio/dio.dart';

class WellnessProfileStep3RequestModel {
  final String phoneNumber;
  final String certificateName;
  final String issuingOrganisation;
  final String yearOfCompletion;
  final String? coachingCertificatePath;
  final String? coachingCertificateName;
  final String? additionalTrainingPath;
  final String? additionalTrainingName;
  final bool detailsConfirmed;

  const WellnessProfileStep3RequestModel({
    required this.phoneNumber,
    required this.certificateName,
    required this.issuingOrganisation,
    required this.yearOfCompletion,
    this.coachingCertificatePath,
    this.coachingCertificateName,
    this.additionalTrainingPath,
    this.additionalTrainingName,
    required this.detailsConfirmed,
  });

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'phone_number': phoneNumber,
      'certificate_name': certificateName,
      'issuing_organisation': issuingOrganisation,
      'year_of_completion': yearOfCompletion,
      'details_confirmed': detailsConfirmed.toString(),
    };

    if (coachingCertificatePath != null &&
        coachingCertificatePath!.isNotEmpty) {
      map['coaching_certificate'] = await MultipartFile.fromFile(
        coachingCertificatePath!,
        filename: coachingCertificateName,
      );
    }

    if (additionalTrainingPath != null && additionalTrainingPath!.isNotEmpty) {
      map['additional_training'] = await MultipartFile.fromFile(
        additionalTrainingPath!,
        filename: additionalTrainingName,
      );
    }

    return FormData.fromMap(map);
  }
}

class WellnessStep3DocumentModel {
  final int? id;
  final String docType;
  final String filename;
  final String fileUrl;

  const WellnessStep3DocumentModel({
    this.id,
    required this.docType,
    required this.filename,
    required this.fileUrl,
  });

  factory WellnessStep3DocumentModel.fromJson(Map<dynamic, dynamic> json) {
    return WellnessStep3DocumentModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      docType: json['doc_type']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
    );
  }
}

class WellnessProfileStep3ResponseModel {
  final String message;
  final int? id;
  final String certificateName;
  final String issuingOrganisation;
  final int? yearOfCompletion;
  final bool detailsConfirmed;
  final String verificationStatus;
  final bool isApproved;
  final List<WellnessStep3DocumentModel> documents;
  final String? nextStep;

  const WellnessProfileStep3ResponseModel({
    required this.message,
    this.id,
    required this.certificateName,
    required this.issuingOrganisation,
    this.yearOfCompletion,
    required this.detailsConfirmed,
    required this.verificationStatus,
    required this.isApproved,
    required this.documents,
    this.nextStep,
  });

  factory WellnessProfileStep3ResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    final rawDocs = json['documents'];
    final docs = rawDocs is List
        ? rawDocs
            .whereType<Map>()
            .map((e) => WellnessStep3DocumentModel.fromJson(e))
            .toList()
        : <WellnessStep3DocumentModel>[];

    return WellnessProfileStep3ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      certificateName: json['certificate_name']?.toString() ?? '',
      issuingOrganisation: json['issuing_organisation']?.toString() ?? '',
      yearOfCompletion: json['year_of_completion'] is int
          ? json['year_of_completion'] as int
          : int.tryParse(json['year_of_completion']?.toString() ?? ''),
      detailsConfirmed: json['details_confirmed'] == true,
      verificationStatus: json['verification_status']?.toString() ?? '',
      isApproved: json['is_approved'] == true,
      documents: docs,
      nextStep: json['next_step']?.toString(),
    );
  }
}
