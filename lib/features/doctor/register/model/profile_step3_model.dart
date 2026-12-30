import 'dart:io';

import 'package:dio/dio.dart';

class ProfileStep3RequestModel {
  final String phoneNumber;
  final String registrationNumber;
  final String registrationCouncil;
  final String? registrationValidity;
  final bool detailsConfirmed;
  final String? registrationCertificatePath;
  final String? qualificationCertificatePath;

  const ProfileStep3RequestModel({
    required this.phoneNumber,
    required this.registrationNumber,
    required this.registrationCouncil,
    this.registrationValidity,
    this.detailsConfirmed = true,
    this.registrationCertificatePath,
    this.qualificationCertificatePath,
  });

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'phone_number': phoneNumber,
      'registration_number': registrationNumber,
      'registration_council': registrationCouncil,
      'details_confirmed': detailsConfirmed.toString(),
    };

    if (registrationValidity != null && registrationValidity!.isNotEmpty) {
      map['registration_validity'] = registrationValidity;
    }

    if (registrationCertificatePath != null &&
        registrationCertificatePath!.isNotEmpty) {
      final fileName =
          registrationCertificatePath!.split(Platform.pathSeparator).last;
      map['registration_certificate'] = await MultipartFile.fromFile(
        registrationCertificatePath!,
        filename: fileName,
      );
    }

    if (qualificationCertificatePath != null &&
        qualificationCertificatePath!.isNotEmpty) {
      final fileName =
          qualificationCertificatePath!.split(Platform.pathSeparator).last;
      map['qualification_certificate'] = await MultipartFile.fromFile(
        qualificationCertificatePath!,
        filename: fileName,
      );
    }

    return FormData.fromMap(map);
  }
}

class ProfileStep3DocumentModel {
  final int? id;
  final String docType;
  final String filename;
  final String fileUrl;

  const ProfileStep3DocumentModel({
    this.id,
    required this.docType,
    required this.filename,
    required this.fileUrl,
  });

  factory ProfileStep3DocumentModel.fromJson(Map<dynamic, dynamic> json) {
    return ProfileStep3DocumentModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      docType: json['doc_type']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
    );
  }
}

class ProfileStep3ResponseModel {
  final String message;
  final int? id;
  final String registrationNumber;
  final String registrationCouncil;
  final String? registrationValidity;
  final bool detailsConfirmed;
  final List<ProfileStep3DocumentModel> documents;
  final String? nextStep;

  const ProfileStep3ResponseModel({
    required this.message,
    this.id,
    required this.registrationNumber,
    required this.registrationCouncil,
    this.registrationValidity,
    required this.detailsConfirmed,
    required this.documents,
    this.nextStep,
  });

  factory ProfileStep3ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawDocs = json['documents'];
    final docs = rawDocs is List
        ? rawDocs
            .whereType<Map>()
            .map((e) => ProfileStep3DocumentModel.fromJson(e))
            .toList()
        : <ProfileStep3DocumentModel>[];

    return ProfileStep3ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      registrationNumber: json['registration_number']?.toString() ?? '',
      registrationCouncil: json['registration_council']?.toString() ?? '',
      registrationValidity: json['registration_validity']?.toString(),
      detailsConfirmed: json['details_confirmed'] == true,
      documents: docs,
      nextStep: json['next_step']?.toString(),
    );
  }
}
