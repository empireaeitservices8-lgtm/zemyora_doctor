import 'dart:io';

import 'package:dio/dio.dart';

class YogaProfileStep3RequestModel {
  final String phoneNumber;
  final String certificateName;
  final String issuingInstitute;
  final String certificateId;
  final String? yearOfCompletion;
  final bool detailsConfirmed;
  final String? teachingCertificatePath;
  final String? additionalCertificatePath;

  const YogaProfileStep3RequestModel({
    required this.phoneNumber,
    required this.certificateName,
    required this.issuingInstitute,
    this.certificateId = '',
    this.yearOfCompletion,
    required this.detailsConfirmed,
    this.teachingCertificatePath,
    this.additionalCertificatePath,
  });

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'phone_number': phoneNumber,
      'certificate_name': certificateName,
      'issuing_institute': issuingInstitute,
      if (certificateId.trim().isNotEmpty)
        'certificate_id': certificateId.trim(),
      if (yearOfCompletion != null && yearOfCompletion!.trim().isNotEmpty)
        'year_of_completion': yearOfCompletion!.trim(),
      'details_confirmed': detailsConfirmed.toString(),
    };

    if (teachingCertificatePath != null &&
        teachingCertificatePath!.trim().isNotEmpty) {
      final path = teachingCertificatePath!;
      final fileName = path.split(Platform.pathSeparator).last;
      map['teaching_certificate'] = await MultipartFile.fromFile(
        path,
        filename: fileName,
      );
    }

    if (additionalCertificatePath != null &&
        additionalCertificatePath!.trim().isNotEmpty) {
      final path = additionalCertificatePath!;
      final fileName = path.split(Platform.pathSeparator).last;
      map['additional_certificate'] = await MultipartFile.fromFile(
        path,
        filename: fileName,
      );
    }

    return FormData.fromMap(map);
  }
}

class YogaCredentialDocumentModel {
  final int? id;
  final String docType;
  final String filename;
  final String fileUrl;

  const YogaCredentialDocumentModel({
    this.id,
    this.docType = '',
    this.filename = '',
    this.fileUrl = '',
  });

  factory YogaCredentialDocumentModel.fromJson(Map<dynamic, dynamic> json) {
    return YogaCredentialDocumentModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      docType: json['doc_type']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
    );
  }
}

class YogaProfileStep3ResponseModel {
  final String message;
  final int? id;
  final String certificateName;
  final String issuingInstitute;
  final String certificateId;
  final int? yearOfCompletion;
  final bool detailsConfirmed;
  final String? verificationStatus;
  final List<YogaCredentialDocumentModel> documents;
  final String? nextStep;

  const YogaProfileStep3ResponseModel({
    required this.message,
    this.id,
    this.certificateName = '',
    this.issuingInstitute = '',
    this.certificateId = '',
    this.yearOfCompletion,
    this.detailsConfirmed = false,
    this.verificationStatus,
    this.documents = const [],
    this.nextStep,
  });

  factory YogaProfileStep3ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawDocs = json['documents'];
    final docs = rawDocs is List
        ? rawDocs
            .whereType<Map>()
            .map(YogaCredentialDocumentModel.fromJson)
            .toList()
        : <YogaCredentialDocumentModel>[];

    return YogaProfileStep3ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      certificateName: json['certificate_name']?.toString() ?? '',
      issuingInstitute: json['issuing_institute']?.toString() ?? '',
      certificateId: json['certificate_id']?.toString() ?? '',
      yearOfCompletion: json['year_of_completion'] is int
          ? json['year_of_completion'] as int
          : int.tryParse(json['year_of_completion']?.toString() ?? ''),
      detailsConfirmed: json['details_confirmed'] == true,
      verificationStatus: json['verification_status']?.toString(),
      documents: docs,
      nextStep: json['next_step']?.toString(),
    );
  }
}
