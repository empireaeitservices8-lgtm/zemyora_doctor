import 'dart:io';

import 'package:dio/dio.dart';

class CredentialsOptionsModel {
  final List<String> primaryQualifications;
  final List<String> additionalQualifications;
  final List<String> specialisations;
  final List<String> practiceTypes;
  final List<String> registrationCouncils;
  final List<String> countriesOfPractice;
  final List<String> authorisedJurisdictions;

  const CredentialsOptionsModel({
    this.primaryQualifications = const [],
    this.additionalQualifications = const [],
    this.specialisations = const [],
    this.practiceTypes = const [],
    this.registrationCouncils = const [],
    this.countriesOfPractice = const [],
    this.authorisedJurisdictions = const [],
  });

  factory CredentialsOptionsModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return CredentialsOptionsModel(
      primaryQualifications: parseList(json['primary_qualifications']),
      additionalQualifications: parseList(json['additional_qualifications']),
      specialisations: parseList(json['specialisations']),
      practiceTypes: parseList(json['practice_types']),
      registrationCouncils: parseList(json['registration_councils']),
      countriesOfPractice: parseList(json['countries_of_practice']),
      authorisedJurisdictions: parseList(
        json['authorised_jurisdictions'] ?? json['additional_jurisdictions'],
      ),
    );
  }
}

class UpdateCredentialsRequestModel {
  final String? primaryQualification;
  final String? additionalQualifications;
  final String? specialisation;
  final int? yearsOfExperience;
  final String? practiceType;
  final String? clinicName;
  final String? biography;

  final String? registrationNumber;
  final String? registrationCouncil;
  final String? registrationValidity;
  final bool? detailsConfirmed;
  final String? registrationCertificatePath;
  final String? qualificationCertificatePath;

  final String? countryOfPractice;
  final String? additionalJurisdiction;
  final String? internationalLicenceNumber;
  final String? supportingDocumentPath;

  const UpdateCredentialsRequestModel({
    this.primaryQualification,
    this.additionalQualifications,
    this.specialisation,
    this.yearsOfExperience,
    this.practiceType,
    this.clinicName,
    this.biography,
    this.registrationNumber,
    this.registrationCouncil,
    this.registrationValidity,
    this.detailsConfirmed,
    this.registrationCertificatePath,
    this.qualificationCertificatePath,
    this.countryOfPractice,
    this.additionalJurisdiction,
    this.internationalLicenceNumber,
    this.supportingDocumentPath,
  });

  bool get hasFiles =>
      (registrationCertificatePath != null &&
          registrationCertificatePath!.isNotEmpty) ||
      (qualificationCertificatePath != null &&
          qualificationCertificatePath!.isNotEmpty) ||
      (supportingDocumentPath != null && supportingDocumentPath!.isNotEmpty);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (primaryQualification != null) {
      map['primary_qualification'] = primaryQualification;
    }
    if (additionalQualifications != null) {
      map['additional_qualifications'] = additionalQualifications;
    }
    if (specialisation != null) map['specialisation'] = specialisation;
    if (yearsOfExperience != null) {
      map['years_of_experience'] = yearsOfExperience;
    }
    if (practiceType != null) map['practice_type'] = practiceType;
    if (clinicName != null) map['clinic_name'] = clinicName;
    if (biography != null) map['biography'] = biography;

    if (registrationNumber != null) {
      map['registration_number'] = registrationNumber;
    }
    if (registrationCouncil != null) {
      map['registration_council'] = registrationCouncil;
    }
    if (registrationValidity != null && registrationValidity!.isNotEmpty) {
      map['registration_validity'] = registrationValidity;
    }
    if (detailsConfirmed != null) map['details_confirmed'] = detailsConfirmed;

    if (countryOfPractice != null) {
      map['country_of_practice'] = countryOfPractice;
    }
    if (additionalJurisdiction != null) {
      map['additional_jurisdiction'] = additionalJurisdiction;
    }
    if (internationalLicenceNumber != null) {
      map['international_licence_number'] = internationalLicenceNumber;
    }
    return map;
  }

  Future<FormData> toFormData() async {
    final map = toJson();
    if (map.containsKey('details_confirmed')) {
      map['details_confirmed'] = map['details_confirmed'].toString();
    }

    if (registrationCertificatePath != null &&
        registrationCertificatePath!.isNotEmpty) {
      final name =
          registrationCertificatePath!.split(Platform.pathSeparator).last;
      map['registration_certificate'] = await MultipartFile.fromFile(
        registrationCertificatePath!,
        filename: name,
      );
    }
    if (qualificationCertificatePath != null &&
        qualificationCertificatePath!.isNotEmpty) {
      final name =
          qualificationCertificatePath!.split(Platform.pathSeparator).last;
      map['qualification_certificate'] = await MultipartFile.fromFile(
        qualificationCertificatePath!,
        filename: name,
      );
    }
    if (supportingDocumentPath != null && supportingDocumentPath!.isNotEmpty) {
      final name = supportingDocumentPath!.split(Platform.pathSeparator).last;
      map['supporting_document'] = await MultipartFile.fromFile(
        supportingDocumentPath!,
        filename: name,
      );
    }

    return FormData.fromMap(map);
  }
}

class ProfessionalCredentialsModel {
  final String message;
  final int? id;
  final String verificationStatus;
  final QualificationsExperienceModel qualifications;
  final MedicalRegistrationDataModel medicalRegistration;
  final InternationalCredentialsDataModel internationalCredentials;

  const ProfessionalCredentialsModel({
    this.message = '',
    this.id,
    required this.verificationStatus,
    required this.qualifications,
    required this.medicalRegistration,
    required this.internationalCredentials,
  });

  factory ProfessionalCredentialsModel.fromJson(Map<dynamic, dynamic> json) {
    final qualMap = json['qualifications_and_experience'] is Map
        ? json['qualifications_and_experience'] as Map
        : json;
    final regMap = json['medical_registration'] is Map
        ? json['medical_registration'] as Map
        : json;
    final intlMap = json['international_credentials'] is Map
        ? json['international_credentials'] as Map
        : json;

    return ProfessionalCredentialsModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      verificationStatus: json['verification_status']?.toString() ?? '',
      qualifications: QualificationsExperienceModel.fromJson(qualMap),
      medicalRegistration: MedicalRegistrationDataModel.fromJson(regMap),
      internationalCredentials:
          InternationalCredentialsDataModel.fromJson(intlMap),
    );
  }
}

class QualificationsExperienceModel {
  final String primaryQualification;
  final String additionalQualifications;
  final String specialisation;
  final int yearsOfExperience;
  final String practiceType;
  final String clinicName;
  final String biography;

  const QualificationsExperienceModel({
    this.primaryQualification = '',
    this.additionalQualifications = '',
    this.specialisation = '',
    this.yearsOfExperience = 0,
    this.practiceType = '',
    this.clinicName = '',
    this.biography = '',
  });

  factory QualificationsExperienceModel.fromJson(Map<dynamic, dynamic> json) {
    final rawExp = json['years_of_experience'] ?? json['experience_years'];
    return QualificationsExperienceModel(
      primaryQualification: (json['primary_qualification'] ??
                  json['qualification'] ??
                  json['qualifications'])
              ?.toString() ??
          '',
      additionalQualifications:
          json['additional_qualifications']?.toString() ?? '',
      specialisation:
          (json['specialisation'] ?? json['specialization'])?.toString() ?? '',
      yearsOfExperience: rawExp is int
          ? rawExp
          : int.tryParse(rawExp?.toString() ?? '') ?? 0,
      practiceType: json['practice_type']?.toString() ?? '',
      clinicName: json['clinic_name']?.toString() ?? '',
      biography: json['biography']?.toString() ?? '',
    );
  }
}

class CredentialDocumentModel {
  final int? id;
  final String filename;
  final String fileUrl;

  const CredentialDocumentModel({
    this.id,
    required this.filename,
    required this.fileUrl,
  });

  factory CredentialDocumentModel.fromJson(Map<dynamic, dynamic> json) {
    return CredentialDocumentModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      filename: json['filename']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
    );
  }
}

class MedicalRegistrationDataModel {
  final String registrationNumber;
  final String registrationCouncil;
  final String registrationValidity;
  final bool detailsConfirmed;
  final CredentialDocumentModel? registrationCertificate;
  final CredentialDocumentModel? qualificationCertificate;

  const MedicalRegistrationDataModel({
    this.registrationNumber = '',
    this.registrationCouncil = '',
    this.registrationValidity = '',
    this.detailsConfirmed = false,
    this.registrationCertificate,
    this.qualificationCertificate,
  });

  factory MedicalRegistrationDataModel.fromJson(Map<dynamic, dynamic> json) {
    CredentialDocumentModel? regCert = json['registration_certificate'] is Map
        ? CredentialDocumentModel.fromJson(
            json['registration_certificate'] as Map,
          )
        : null;
    CredentialDocumentModel? qualCert = json['qualification_certificate'] is Map
        ? CredentialDocumentModel.fromJson(
            json['qualification_certificate'] as Map,
          )
        : null;

    if (json['documents'] is List) {
      for (final item in (json['documents'] as List).whereType<Map>()) {
        final docType = item['doc_type']?.toString().toUpperCase() ?? '';
        if (regCert == null && docType.contains('REGISTRATION')) {
          regCert = CredentialDocumentModel.fromJson(item);
        } else if (qualCert == null && docType.contains('QUALIFICATION')) {
          qualCert = CredentialDocumentModel.fromJson(item);
        }
      }
    }

    return MedicalRegistrationDataModel(
      registrationNumber: json['registration_number']?.toString() ?? '',
      registrationCouncil: (json['registration_council'] ??
                  json['registering_council'])
              ?.toString() ??
          '',
      registrationValidity: json['registration_validity']?.toString() ?? '',
      detailsConfirmed: json['details_confirmed'] == true,
      registrationCertificate: regCert,
      qualificationCertificate: qualCert,
    );
  }
}

class InternationalCredentialsDataModel {
  final String countryOfPractice;
  final bool isInternational;
  final String additionalJurisdiction;
  final String internationalLicenceNumber;
  final CredentialDocumentModel? supportingDocument;

  const InternationalCredentialsDataModel({
    this.countryOfPractice = '',
    this.isInternational = false,
    this.additionalJurisdiction = '',
    this.internationalLicenceNumber = '',
    this.supportingDocument,
  });

  factory InternationalCredentialsDataModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    return InternationalCredentialsDataModel(
      countryOfPractice: json['country_of_practice']?.toString() ?? '',
      isInternational: json['is_international'] == true,
      additionalJurisdiction: json['additional_jurisdiction']?.toString() ?? '',
      internationalLicenceNumber:
          json['international_licence_number']?.toString() ?? '',
      supportingDocument: json['supporting_document'] is Map
          ? CredentialDocumentModel.fromJson(
              json['supporting_document'] as Map,
            )
          : null,
    );
  }
}
