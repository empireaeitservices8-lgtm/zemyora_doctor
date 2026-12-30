import 'package:intl/intl.dart';

class PatientConsultationCountsModel {
  final int all;
  final int initial;
  final int followUp;

  const PatientConsultationCountsModel({
    this.all = 0,
    this.initial = 0,
    this.followUp = 0,
  });

  factory PatientConsultationCountsModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return PatientConsultationCountsModel(
      all: parseInt(json['all']),
      initial: parseInt(json['initial']),
      followUp: parseInt(json['follow_up']),
    );
  }
}

class PatientConsultationItemModel {
  final int? id;
  final String bookingCode;
  final String visitType;
  final String mode;
  final String status;
  final String startAtUtc;
  final String endAtUtc;

  const PatientConsultationItemModel({
    this.id,
    this.bookingCode = '',
    this.visitType = '',
    this.mode = 'VIDEO',
    this.status = '',
    this.startAtUtc = '',
    this.endAtUtc = '',
  });

  factory PatientConsultationItemModel.fromJson(Map<dynamic, dynamic> json) {
    return PatientConsultationItemModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      bookingCode: json['booking_code']?.toString() ?? '',
      visitType: json['visit_type']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'VIDEO',
      status: json['status']?.toString() ?? '',
      startAtUtc: json['start_at_utc']?.toString() ?? '',
      endAtUtc: json['end_at_utc']?.toString() ?? '',
    );
  }

  bool get isAudio => mode.toUpperCase() == 'AUDIO';
  bool get isFollowUp => visitType.toUpperCase() == 'FOLLOW_UP';

  String get visitTypeLabel =>
      isFollowUp ? 'Follow-up' : 'Initial consultation';

  String get modeLabel => isAudio ? 'Audio' : 'Video';

  String get statusLabel {
    final s = status.trim();
    if (s.isEmpty) return '';
    return '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';
  }

  String get formattedDate {
    if (startAtUtc.trim().isEmpty) return '';
    final dt = DateTime.tryParse(startAtUtc)?.toLocal();
    if (dt == null) return startAtUtc;
    return DateFormat('d MMM yyyy').format(dt);
  }

  String get formattedTime {
    if (startAtUtc.trim().isEmpty) return '';
    final dt = DateTime.tryParse(startAtUtc)?.toLocal();
    if (dt == null) return '';
    return DateFormat('hh:mm a').format(dt);
  }

  String get subtitle {
    final parts = <String>[
      visitTypeLabel,
      modeLabel,
      if (formattedTime.isNotEmpty) formattedTime,
      if (bookingCode.isNotEmpty) bookingCode,
    ];
    return parts.join(' • ');
  }
}

class PatientConsultationsResponseModel {
  final int? patientId;
  final String patientName;
  final int totalVisits;
  final String tab;
  final PatientConsultationCountsModel counts;
  final int count;
  final List<PatientConsultationItemModel> results;

  const PatientConsultationsResponseModel({
    this.patientId,
    this.patientName = '',
    this.totalVisits = 0,
    this.tab = 'all',
    this.counts = const PatientConsultationCountsModel(),
    this.count = 0,
    this.results = const [],
  });

  factory PatientConsultationsResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    final rawList = json['results'];
    final items = rawList is List
        ? rawList
            .whereType<Map>()
            .map(PatientConsultationItemModel.fromJson)
            .toList()
        : <PatientConsultationItemModel>[];

    return PatientConsultationsResponseModel(
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse(json['patient_id']?.toString() ?? ''),
      patientName: json['patient_name']?.toString() ?? '',
      totalVisits: parseInt(json['total_visits']),
      tab: json['tab']?.toString() ?? 'all',
      counts: json['counts'] is Map
          ? PatientConsultationCountsModel.fromJson(json['counts'] as Map)
          : const PatientConsultationCountsModel(),
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? items.length,
      results: items,
    );
  }
}
