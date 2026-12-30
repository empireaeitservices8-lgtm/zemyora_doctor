import 'package:intl/intl.dart';

enum YogaStudentsTab { all, current }

extension YogaStudentsTabX on YogaStudentsTab {
  String get apiTab => switch (this) {
        YogaStudentsTab.all => 'ALL',
        YogaStudentsTab.current => 'CURRENT',
      };
}

class YogaLearnersCounts {
  final int all;
  final int current;
  final int past;

  const YogaLearnersCounts({
    this.all = 0,
    this.current = 0,
    this.past = 0,
  });

  factory YogaLearnersCounts.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return YogaLearnersCounts(
      all: _asInt(map['all']),
      current: _asInt(map['current']),
      past: _asInt(map['past']),
    );
  }
}

class YogaLearnersListResponse {
  final String tab;
  final YogaLearnersCounts counts;
  final int count;
  final List<YogaLearnerItemModel> results;

  const YogaLearnersListResponse({
    required this.tab,
    required this.counts,
    required this.count,
    required this.results,
  });

  factory YogaLearnersListResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawResults = map['results'];

    return YogaLearnersListResponse(
      tab: map['tab']?.toString().trim().toUpperCase() ?? 'ALL',
      counts: YogaLearnersCounts.fromJson(map['counts']),
      count: _asInt(map['count']),
      results: rawResults is List
          ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(YogaLearnerItemModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class YogaLearnerItemModel {
  final int id;
  final String name;
  final String initials;
  final String country;
  final String level;
  final String subtitle;
  final String status;
  final String statusLabel;
  final String activityText;
  final int classesCompleted;
  final bool hasProgramme;

  const YogaLearnerItemModel({
    required this.id,
    required this.name,
    required this.initials,
    required this.country,
    required this.level,
    required this.subtitle,
    required this.status,
    required this.statusLabel,
    required this.activityText,
    required this.classesCompleted,
    required this.hasProgramme,
  });

  factory YogaLearnerItemModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawName = map['name']?.toString().trim() ?? '';
    final rawInitials = map['initials']?.toString().trim() ?? '';
    final rawStatus = map['status']?.toString().trim().toUpperCase() ?? '';
    final rawStatusLabel = map['status_label']?.toString().trim() ?? '';

    return YogaLearnerItemModel(
      id: _asInt(map['id']),
      name: rawName,
      initials: rawInitials.isNotEmpty ? rawInitials : _computeInitials(rawName),
      country: map['country']?.toString().trim() ?? '',
      level: map['level']?.toString().trim() ?? '',
      subtitle: map['subtitle']?.toString().trim() ?? '',
      status: rawStatus,
      statusLabel: rawStatusLabel.isNotEmpty
          ? rawStatusLabel
          : (rawStatus == 'CURRENT' ? 'Current' : 'Past'),
      activityText: map['activity_text']?.toString().trim() ?? '',
      classesCompleted: _asInt(map['classes_completed']),
      hasProgramme: map['has_programme'] == true,
    );
  }

  bool get isCurrent => status.toUpperCase() == 'CURRENT';
}

class YogaLearnerDetailModel {
  final String? message;
  final int id;
  final String name;
  final String level;
  final String country;
  final YogaAssignedProgrammeModel? assignedProgramme;
  final YogaWeeklyPracticeModel weeklyPractice;
  final YogaAttendanceModel attendance;
  final String weeklyReportNote;
  final String? weeklyReportUpdatedAt;

  const YogaLearnerDetailModel({
    this.message,
    required this.id,
    required this.name,
    required this.level,
    required this.country,
    this.assignedProgramme,
    required this.weeklyPractice,
    required this.attendance,
    required this.weeklyReportNote,
    this.weeklyReportUpdatedAt,
  });

  factory YogaLearnerDetailModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final prog = map['assigned_programme'];
    final updated = map['weekly_report_updated_at']?.toString().trim();
    final msg = map['message']?.toString().trim();

    return YogaLearnerDetailModel(
      message: msg != null && msg.isNotEmpty ? msg : null,
      id: _asInt(map['id']),
      name: map['name']?.toString().trim() ?? '',
      level: map['level']?.toString().trim() ?? '',
      country: map['country']?.toString().trim() ?? '',
      assignedProgramme: prog is Map<String, dynamic>
          ? YogaAssignedProgrammeModel.fromJson(prog)
          : null,
      weeklyPractice: YogaWeeklyPracticeModel.fromJson(map['weekly_practice']),
      attendance: YogaAttendanceModel.fromJson(map['attendance']),
      weeklyReportNote: map['weekly_report_note']?.toString().trim() ?? '',
      weeklyReportUpdatedAt:
          updated != null && updated.isNotEmpty ? updated : null,
    );
  }

  String get initials => _computeInitials(name);

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : '';
  }

  String get displayCountry {
    if (country.toUpperCase() == 'IN') return 'India';
    return country;
  }
}

class YogaAssignedProgrammeModel {
  final int id;
  final String name;
  final String level;
  final String startDate;
  final String endDate;
  final int durationDays;
  final String reminderTime;
  final String status;
  final List<YogaDailyPracticeEntry> dailyPractices;
  final YogaPracticeSummary? yogaPractice;
  final YogaPracticeSummary? meditationPractice;
  final YogaPracticeSummary? breathingPractice;

  const YogaAssignedProgrammeModel({
    required this.id,
    required this.name,
    required this.level,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.reminderTime,
    required this.status,
    required this.dailyPractices,
    this.yogaPractice,
    this.meditationPractice,
    this.breathingPractice,
  });

  factory YogaAssignedProgrammeModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawDaily = map['daily_practices'];
    final yoga = map['yoga_practice'];
    final med = map['meditation_practice'];
    final breath = map['breathing_practice'];

    return YogaAssignedProgrammeModel(
      id: _asInt(map['id']),
      name: map['name']?.toString().trim() ?? '',
      level: map['level']?.toString().trim() ?? '',
      startDate: map['start_date']?.toString().trim() ?? '',
      endDate: map['end_date']?.toString().trim() ?? '',
      durationDays: _asInt(map['duration_days']),
      reminderTime: map['reminder_time']?.toString().trim() ?? '',
      status: map['status']?.toString().trim().toUpperCase() ?? 'SCHEDULED',
      dailyPractices: rawDaily is List
          ? rawDaily
              .whereType<Map<String, dynamic>>()
              .map(YogaDailyPracticeEntry.fromJson)
              .toList()
          : const [],
      yogaPractice: yoga is Map<String, dynamic>
          ? YogaPracticeSummary.fromJson(yoga)
          : null,
      meditationPractice: med is Map<String, dynamic>
          ? YogaPracticeSummary.fromJson(med)
          : null,
      breathingPractice: breath is Map<String, dynamic>
          ? YogaPracticeSummary.fromJson(breath)
          : null,
    );
  }

  String get displayStatus {
    if (status.isEmpty) return 'Scheduled';
    final lower = status.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  String get formattedDateRange {
    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);
    if (start != null && end != null) {
      if (start.month == end.month && start.year == end.year) {
        return '${start.day}–${DateFormat('d MMM yyyy').format(end)}';
      }
      return '${DateFormat('d MMM').format(start)}–${DateFormat('d MMM yyyy').format(end)}';
    }
    if (start != null) return DateFormat('d MMM yyyy').format(start);
    return startDate;
  }

  String get metaSummary {
    final parts = <String>[
      if (formattedDateRange.isNotEmpty) formattedDateRange,
      if (level.isNotEmpty) level,
      if (durationDays > 0) '$durationDays days',
    ];
    return parts.join(' • ');
  }
}

class YogaDailyPracticeEntry {
  final String category;
  final String categoryLabel;
  final YogaPracticeSummary? practice;

  const YogaDailyPracticeEntry({
    required this.category,
    required this.categoryLabel,
    this.practice,
  });

  factory YogaDailyPracticeEntry.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final p = map['practice'];
    return YogaDailyPracticeEntry(
      category: map['category']?.toString().trim() ?? '',
      categoryLabel: map['category_label']?.toString().trim() ?? '',
      practice: p is Map<String, dynamic>
          ? YogaPracticeSummary.fromJson(p)
          : null,
    );
  }
}

class YogaPracticeSummary {
  final int id;
  final String title;
  final String category;
  final String categoryLabel;
  final String level;
  final String levelLabel;
  final int durationMinutes;

  const YogaPracticeSummary({
    required this.id,
    required this.title,
    required this.category,
    required this.categoryLabel,
    required this.level,
    required this.levelLabel,
    required this.durationMinutes,
  });

  factory YogaPracticeSummary.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return YogaPracticeSummary(
      id: _asInt(map['id']),
      title: map['title']?.toString().trim() ?? '',
      category: map['category']?.toString().trim() ?? '',
      categoryLabel: map['category_label']?.toString().trim() ?? '',
      level: map['level']?.toString().trim() ?? '',
      levelLabel: map['level_label']?.toString().trim() ?? '',
      durationMinutes: _asInt(map['duration_minutes']),
    );
  }

  String get durationLabel => durationMinutes > 0 ? '$durationMinutes min' : '';
}

class YogaWeeklyPracticeModel {
  final int completed;
  final int scheduled;
  final int percentage;

  const YogaWeeklyPracticeModel({
    this.completed = 0,
    this.scheduled = 0,
    this.percentage = 0,
  });

  factory YogaWeeklyPracticeModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return YogaWeeklyPracticeModel(
      completed: _asInt(map['completed']),
      scheduled: _asInt(map['scheduled']),
      percentage: _asInt(map['percentage']),
    );
  }
}

class YogaAttendanceModel {
  final int attended;
  final int total;

  const YogaAttendanceModel({
    this.attended = 0,
    this.total = 0,
  });

  factory YogaAttendanceModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return YogaAttendanceModel(
      attended: _asInt(map['attended']),
      total: _asInt(map['total']),
    );
  }
}

class YogaLearnerProgrammeResponse {
  final int patientId;
  final String patientName;
  final YogaAssignedProgrammeModel? programme;

  const YogaLearnerProgrammeResponse({
    required this.patientId,
    required this.patientName,
    this.programme,
  });

  factory YogaLearnerProgrammeResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final prog = map['programme'];
    return YogaLearnerProgrammeResponse(
      patientId: _asInt(map['patient_id']),
      patientName: map['patient_name']?.toString().trim() ?? '',
      programme: prog is Map<String, dynamic>
          ? YogaAssignedProgrammeModel.fromJson(prog)
          : null,
    );
  }
}

class YogaPracticesListResponse {
  final String category;
  final int count;
  final List<YogaPracticeSummary> results;

  const YogaPracticesListResponse({
    required this.category,
    required this.count,
    required this.results,
  });

  factory YogaPracticesListResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawResults = map['results'];
    return YogaPracticesListResponse(
      category: map['category']?.toString().trim().toUpperCase() ?? '',
      count: _asInt(map['count']),
      results: rawResults is List
          ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(YogaPracticeSummary.fromJson)
              .toList()
          : const [],
    );
  }
}

String _computeInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return parts.isNotEmpty && parts.first.isNotEmpty
      ? parts.first.substring(0, 1).toUpperCase()
      : '?';
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
