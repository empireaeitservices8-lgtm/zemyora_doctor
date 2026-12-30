import 'package:intl/intl.dart';

class YogaTodayClassesModel {
  final int upcoming;
  final int bookings;
  final int completed;

  const YogaTodayClassesModel({
    this.upcoming = 0,
    this.bookings = 0,
    this.completed = 0,
  });

  factory YogaTodayClassesModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return YogaTodayClassesModel(
      upcoming: parseInt(json['upcoming']),
      bookings: parseInt(json['bookings']),
      completed: parseInt(json['completed']),
    );
  }
}

class YogaHomeSessionModel {
  final int id;
  final String title;
  final String category;
  final String level;
  final String sessionFormat;
  final String startAtUtc;
  final int durationMinutes;
  final int bookedCount;
  final int capacity;
  final String status;
  final String? thumbnailUrl;

  const YogaHomeSessionModel({
    required this.id,
    required this.title,
    this.category = '',
    this.level = '',
    this.sessionFormat = 'Group',
    this.startAtUtc = '',
    this.durationMinutes = 45,
    this.bookedCount = 0,
    this.capacity = 0,
    this.status = 'UPCOMING',
    this.thumbnailUrl,
  });

  factory YogaHomeSessionModel.fromJson(Map<dynamic, dynamic> json) {
    int parseInt(dynamic v, [int fallback = 0]) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? fallback;

    return YogaHomeSessionModel(
      id: parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      level: json['level']?.toString() ?? '',
      sessionFormat: json['session_format']?.toString() ?? 'Group',
      startAtUtc: json['start_at_utc']?.toString() ?? '',
      durationMinutes: parseInt(json['duration_minutes'], 45),
      bookedCount: parseInt(json['booked_count']),
      capacity: parseInt(json['capacity']),
      status: json['status']?.toString() ?? 'UPCOMING',
      thumbnailUrl: json['thumbnail_url']?.toString(),
    );
  }

  DateTime? get localStartTime => DateTime.tryParse(startAtUtc)?.toLocal();

  String get formattedStartTime {
    final dt = localStartTime;
    if (dt == null) return '';
    return DateFormat('hh:mm a').format(dt);
  }

  String get formattedTimeRange {
    final dt = localStartTime;
    if (dt == null) return '';
    final end = dt.add(Duration(minutes: durationMinutes));
    return '${DateFormat('h:mm').format(dt)}–${DateFormat('h:mm a').format(end)}';
  }

  String get dateShort {
    final dt = localStartTime;
    if (dt == null) return '';
    return DateFormat('d MMMM').format(dt);
  }

  String get dateFull {
    final dt = localStartTime;
    if (dt == null) return '';
    return DateFormat('EEEE, d MMMM yyyy').format(dt);
  }

  String get metaLine {
    final parts = <String>[
      if (level.isNotEmpty) level,
      if (sessionFormat.isNotEmpty) sessionFormat,
      if (durationMinutes > 0) '$durationMinutes min',
    ];
    return parts.join(' • ');
  }

  String get bookedFraction => '$bookedCount / $capacity booked';

  String get learnersBookedLabel =>
      '$bookedCount ${bookedCount == 1 ? 'learner' : 'learners'} booked';
}

class YogaHomeResponseModel {
  final int? id;
  final String role;
  final String roleLabel;
  final String homeRoute;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profilePhotoUrl;
  final String certifications;
  final String specialties;
  final String verificationStatus;
  final bool isApproved;
  final YogaTodayClassesModel todayClasses;
  final YogaHomeSessionModel? nextLiveSession;
  final List<String> quickActions;
  final List<YogaHomeSessionModel> upcomingToday;

  const YogaHomeResponseModel({
    this.id,
    this.role = '',
    this.roleLabel = '',
    this.homeRoute = '',
    this.fullName = '',
    this.email = '',
    this.phoneNumber = '',
    this.profilePhotoUrl,
    this.certifications = '',
    this.specialties = '',
    this.verificationStatus = '',
    this.isApproved = false,
    this.todayClasses = const YogaTodayClassesModel(),
    this.nextLiveSession,
    this.quickActions = const [],
    this.upcomingToday = const [],
  });

  factory YogaHomeResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawQuick = json['quick_actions'];
    final quickList = rawQuick is List
        ? rawQuick.map((e) => e.toString()).toList()
        : <String>[];

    final rawUpcoming = json['upcoming_today'];
    final upcomingList = rawUpcoming is List
        ? rawUpcoming
            .whereType<Map>()
            .map(YogaHomeSessionModel.fromJson)
            .toList()
        : <YogaHomeSessionModel>[];

    return YogaHomeResponseModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      role: json['role']?.toString() ?? '',
      roleLabel: json['role_label']?.toString() ?? '',
      homeRoute: json['home_route']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      profilePhotoUrl: json['profile_photo_url']?.toString(),
      certifications: json['certifications']?.toString() ?? '',
      specialties: json['specialties']?.toString() ?? '',
      verificationStatus: json['verification_status']?.toString() ?? '',
      isApproved: json['is_approved'] == true,
      todayClasses: json['today_classes'] is Map
          ? YogaTodayClassesModel.fromJson(json['today_classes'] as Map)
          : const YogaTodayClassesModel(),
      nextLiveSession: json['next_live_session'] is Map
          ? YogaHomeSessionModel.fromJson(json['next_live_session'] as Map)
          : null,
      quickActions: quickList,
      upcomingToday: upcomingList,
    );
  }
}
