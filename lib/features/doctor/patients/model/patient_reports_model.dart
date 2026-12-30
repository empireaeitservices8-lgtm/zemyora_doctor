import 'package:intl/intl.dart';

class PatientReportItemModel {
  final int? id;
  final String title;
  final String mimeType;
  final int sizeBytes;
  final String uploadedAt;
  final String downloadUrl;

  const PatientReportItemModel({
    this.id,
    required this.title,
    this.mimeType = '',
    this.sizeBytes = 0,
    this.uploadedAt = '',
    this.downloadUrl = '',
  });

  factory PatientReportItemModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return PatientReportItemModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      title: json['title']?.toString() ?? 'Untitled report',
      mimeType: json['mime_type']?.toString() ?? '',
      sizeBytes: parseInt(json['size_bytes']),
      uploadedAt: json['uploaded_at']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString() ?? '',
    );
  }

  String get fileTypeLabel {
    final lower = mimeType.toLowerCase();
    if (lower.contains('pdf')) return 'PDF';
    if (lower.contains('png')) return 'PNG';
    if (lower.contains('jpeg') || lower.contains('jpg')) return 'JPG';
    if (lower.contains('image')) return 'Image';
    return 'File';
  }

  String get formattedSize {
    if (sizeBytes <= 0) return '';
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(kb >= 100 ? 0 : 1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get formattedUploadedDate {
    if (uploadedAt.trim().isEmpty) return '';
    final dt = DateTime.tryParse(uploadedAt)?.toLocal();
    if (dt == null) return uploadedAt;
    return DateFormat('d MMM yyyy').format(dt);
  }

  String get subtitle {
    final parts = <String>[
      fileTypeLabel,
      if (formattedSize.isNotEmpty) formattedSize,
      if (formattedUploadedDate.isNotEmpty) formattedUploadedDate,
    ];
    return parts.join(' • ');
  }
}

class PatientReportsResponseModel {
  final int count;
  final List<PatientReportItemModel> results;

  const PatientReportsResponseModel({
    this.count = 0,
    this.results = const [],
  });

  factory PatientReportsResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawList = json['results'];
    final items = rawList is List
        ? rawList
            .whereType<Map>()
            .map(PatientReportItemModel.fromJson)
            .toList()
        : <PatientReportItemModel>[];

    final parsedCount = json['count'] is int
        ? json['count'] as int
        : int.tryParse(json['count']?.toString() ?? '') ?? items.length;

    return PatientReportsResponseModel(
      count: parsedCount,
      results: items,
    );
  }
}
