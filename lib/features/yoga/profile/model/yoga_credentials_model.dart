class YogaCredentialsModel {
  final String? message;
  final int id;
  final String primaryQualification;
  final List<String> specialisations;
  final String certificateName;
  final String issuingInstitute;
  final String certificateId;
  final int? yearOfCompletion;
  final bool detailsConfirmed;
  final String verificationStatus;
  final List<YogaCredentialDocumentModel> documents;

  const YogaCredentialsModel({
    this.message,
    required this.id,
    required this.primaryQualification,
    required this.specialisations,
    required this.certificateName,
    required this.issuingInstitute,
    required this.certificateId,
    this.yearOfCompletion,
    required this.detailsConfirmed,
    required this.verificationStatus,
    required this.documents,
  });

  factory YogaCredentialsModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final msg = map['message']?.toString().trim();
    final rawSpecs = map['specialisations'];
    final rawDocs = map['documents'];
    final rawYear = map['year_of_completion'];

    List<String> parsedSpecs = const [];
    if (rawSpecs is List) {
      parsedSpecs = rawSpecs
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (rawSpecs is String && rawSpecs.trim().isNotEmpty) {
      parsedSpecs = rawSpecs
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return YogaCredentialsModel(
      message: msg != null && msg.isNotEmpty ? msg : null,
      id: _asInt(map['id']),
      primaryQualification:
          map['primary_qualification']?.toString().trim() ?? '',
      specialisations: parsedSpecs,
      certificateName: map['certificate_name']?.toString().trim() ?? '',
      issuingInstitute: map['issuing_institute']?.toString().trim() ?? '',
      certificateId: map['certificate_id']?.toString().trim() ?? '',
      yearOfCompletion: rawYear != null ? _asInt(rawYear) : null,
      detailsConfirmed: map['details_confirmed'] == true,
      verificationStatus:
          map['verification_status']?.toString().trim().toUpperCase() ?? '',
      documents: rawDocs is List
          ? rawDocs
              .whereType<Map<String, dynamic>>()
              .map(YogaCredentialDocumentModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class YogaCredentialDocumentModel {
  final int id;
  final String docType;
  final String filename;
  final String? fileUrl;

  const YogaCredentialDocumentModel({
    required this.id,
    required this.docType,
    required this.filename,
    this.fileUrl,
  });

  factory YogaCredentialDocumentModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final url = map['file_url']?.toString().trim();
    return YogaCredentialDocumentModel(
      id: _asInt(map['id']),
      docType: map['doc_type']?.toString().trim().toUpperCase() ?? '',
      filename: map['filename']?.toString().trim() ?? '',
      fileUrl: url != null && url.isNotEmpty ? url : null,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
