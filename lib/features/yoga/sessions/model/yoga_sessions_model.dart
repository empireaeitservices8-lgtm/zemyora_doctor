import 'package:intl/intl.dart';

enum YogaSessionTab { upcoming, completed, cancelled }

class YogaSessionsListResponse {
  final int count;
  final List<String> datesWithSessions;
  final List<YogaSessionModel> results;

  const YogaSessionsListResponse({
    required this.count,
    required this.datesWithSessions,
    required this.results,
  });

  factory YogaSessionsListResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawDates = map['dates_with_sessions'];
    final rawResults = map['results'];

    return YogaSessionsListResponse(
      count: _asInt(map['count']),
      datesWithSessions: rawDates is List
          ? rawDates
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
          : const [],
      results: rawResults is List
          ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(YogaSessionModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class YogaSessionModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final String level;
  final String sessionFormat;
  final String startAtUtc;
  final String endAtUtc;
  final int durationMinutes;
  final int capacity;
  final int bookedCount;
  final int spotsLeft;
  final double feeAmount;
  final String currency;
  final String status;
  final bool canStart;
  final String? roomId;
  final String cancellationReason;
  final String? thumbnailUrl;
  final String? message;

  const YogaSessionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.level,
    required this.sessionFormat,
    required this.startAtUtc,
    required this.endAtUtc,
    required this.durationMinutes,
    required this.capacity,
    required this.bookedCount,
    required this.spotsLeft,
    required this.feeAmount,
    required this.currency,
    required this.status,
    required this.canStart,
    this.roomId,
    required this.cancellationReason,
    this.thumbnailUrl,
    this.message,
  });

  factory YogaSessionModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final thumb = map['thumbnail_url']?.toString().trim();
    final room = map['room_id']?.toString().trim();
    final msg = map['message']?.toString().trim();

    return YogaSessionModel(
      id: _asInt(map['id']),
      title: map['title']?.toString().trim() ?? '',
      description: map['description']?.toString().trim() ?? '',
      category: map['category']?.toString().trim() ?? '',
      level: map['level']?.toString().trim() ?? '',
      sessionFormat: map['session_format']?.toString().trim() ?? 'Group',
      startAtUtc: map['start_at_utc']?.toString().trim() ?? '',
      endAtUtc: map['end_at_utc']?.toString().trim() ?? '',
      durationMinutes: _asInt(map['duration_minutes']),
      capacity: _asInt(map['capacity']),
      bookedCount: _asInt(map['booked_count']),
      spotsLeft: _asInt(map['spots_left']),
      feeAmount: _asDouble(map['fee_amount']),
      currency: map['currency']?.toString().trim().isNotEmpty == true
          ? map['currency'].toString().trim()
          : 'INR',
      status: map['status']?.toString().trim().toUpperCase() ?? 'UPCOMING',
      canStart: map['can_start'] == true,
      roomId: room != null && room.isNotEmpty ? room : null,
      cancellationReason: map['cancellation_reason']?.toString().trim() ?? '',
      thumbnailUrl: thumb != null && thumb.isNotEmpty ? thumb : null,
      message: msg != null && msg.isNotEmpty ? msg : null,
    );
  }

  YogaSessionTab get tabStatus {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return YogaSessionTab.completed;
      case 'CANCELLED':
        return YogaSessionTab.cancelled;
      default:
        return YogaSessionTab.upcoming;
    }
  }

  String get timeRange {
    final startLocal = _parseLocal(startAtUtc);
    if (startLocal == null) {
      return durationMinutes > 0 ? '$durationMinutes min' : '';
    }
    final endLocal = _parseLocal(endAtUtc) ??
        startLocal.add(Duration(minutes: durationMinutes));
    final tz = startLocal.timeZoneName;

    final startPeriod = DateFormat('a').format(startLocal);
    final endPeriod = DateFormat('a').format(endLocal);

    if (startPeriod == endPeriod) {
      final startStr = DateFormat('h:mm').format(startLocal);
      final endStr = DateFormat('h:mm a').format(endLocal);
      return tz.isNotEmpty ? '$startStr–$endStr $tz' : '$startStr–$endStr';
    } else {
      final startStr = DateFormat('h:mm a').format(startLocal);
      final endStr = DateFormat('h:mm a').format(endLocal);
      return tz.isNotEmpty ? '$startStr–$endStr $tz' : '$startStr–$endStr';
    }
  }

  String get statusMetaLabel => switch (tabStatus) {
        YogaSessionTab.upcoming => '$bookedCount / $capacity booked',
        YogaSessionTab.completed =>
          '$bookedCount ${bookedCount == 1 ? 'learner' : 'learners'} attended',
        YogaSessionTab.cancelled => 'Learners notified',
      };

  String get badgeLabel => switch (tabStatus) {
        YogaSessionTab.upcoming => sessionFormat,
        YogaSessionTab.completed => 'Completed',
        YogaSessionTab.cancelled => 'Cancelled',
      };

  String get dateShort {
    final startLocal = _parseLocal(startAtUtc);
    if (startLocal == null) return '';
    return DateFormat('d MMMM').format(startLocal);
  }

  String get dateFull {
    final startLocal = _parseLocal(startAtUtc);
    if (startLocal == null) return '';
    return DateFormat('EEEE, d MMMM yyyy').format(startLocal);
  }

  String get currencySymbol => currency.toUpperCase() == 'USD' ? '\$' : '₹';

  String get formattedFee => feeAmount == feeAmount.roundToDouble()
      ? feeAmount.toInt().toString()
      : feeAmount.toStringAsFixed(2);
}

class YogaSessionParticipantsResponse {
  final int sessionId;
  final String title;
  final int bookedCount;
  final int capacity;
  final int spotsLeft;
  final List<YogaParticipantModel> participants;

  const YogaSessionParticipantsResponse({
    required this.sessionId,
    required this.title,
    required this.bookedCount,
    required this.capacity,
    required this.spotsLeft,
    required this.participants,
  });

  factory YogaSessionParticipantsResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawList = map['participants'];

    return YogaSessionParticipantsResponse(
      sessionId: _asInt(map['session_id']),
      title: map['title']?.toString().trim() ?? '',
      bookedCount: _asInt(map['booked_count']),
      capacity: _asInt(map['capacity']),
      spotsLeft: _asInt(map['spots_left']),
      participants: rawList is List
          ? rawList
              .whereType<Map<String, dynamic>>()
              .map(YogaParticipantModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class YogaParticipantModel {
  final int id;
  final int patientId;
  final String name;
  final String status;
  final bool consentProvided;
  final String attendanceStatus;
  final String? joinedAt;

  const YogaParticipantModel({
    required this.id,
    required this.patientId,
    required this.name,
    required this.status,
    required this.consentProvided,
    required this.attendanceStatus,
    this.joinedAt,
  });

  factory YogaParticipantModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final joined = map['joined_at']?.toString().trim();

    return YogaParticipantModel(
      id: _asInt(map['id']),
      patientId: _asInt(map['patient_id']),
      name: map['name']?.toString().trim() ?? '',
      status: map['status']?.toString().trim().toUpperCase() ?? '',
      consentProvided: map['consent_provided'] == true,
      attendanceStatus:
          map['attendance_status']?.toString().trim().toUpperCase() ??
              'PENDING',
      joinedAt: joined != null && joined.isNotEmpty ? joined : null,
    );
  }

  String get _formattedStatus {
    if (status.isEmpty) return 'Confirmed';
    final lower = status.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  String get statusLine {
    final parts = <String>[
      _formattedStatus,
      consentProvided ? 'Consent provided' : 'Consent pending',
    ];
    if (attendanceStatus.isNotEmpty && attendanceStatus != 'PENDING') {
      final lower = attendanceStatus.toLowerCase();
      parts.add(lower[0].toUpperCase() + lower.substring(1));
    }
    return parts.join(' • ');
  }
}

DateTime? _parseLocal(String raw) {
  if (raw.isEmpty) return null;
  final parsed = DateTime.tryParse(raw);
  return parsed?.toLocal();
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}
