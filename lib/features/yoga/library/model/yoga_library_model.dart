enum YogaLibraryFilter { all, drafts, inReview, published }

extension YogaLibraryFilterX on YogaLibraryFilter {
  String get apiTab => switch (this) {
        YogaLibraryFilter.all => 'ALL',
        YogaLibraryFilter.drafts => 'DRAFTS',
        YogaLibraryFilter.inReview => 'IN_REVIEW',
        YogaLibraryFilter.published => 'PUBLISHED',
      };
}

enum YogaContentStatus { draft, inReview, published }

class YogaLibraryCounts {
  final int all;
  final int drafts;
  final int inReview;
  final int published;

  const YogaLibraryCounts({
    this.all = 0,
    this.drafts = 0,
    this.inReview = 0,
    this.published = 0,
  });

  factory YogaLibraryCounts.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return YogaLibraryCounts(
      all: _asInt(map['all']),
      drafts: _asInt(map['drafts']),
      inReview: _asInt(map['in_review']),
      published: _asInt(map['published']),
    );
  }
}

class YogaLibraryListResponse {
  final String tab;
  final YogaLibraryCounts counts;
  final int count;
  final List<YogaLibraryItemModel> results;

  const YogaLibraryListResponse({
    required this.tab,
    required this.counts,
    required this.count,
    required this.results,
  });

  factory YogaLibraryListResponse.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final rawResults = map['results'];

    return YogaLibraryListResponse(
      tab: map['tab']?.toString().trim().toUpperCase() ?? 'ALL',
      counts: YogaLibraryCounts.fromJson(map['counts']),
      count: _asInt(map['count']),
      results: rawResults is List
          ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(YogaLibraryItemModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class YogaLibraryItemModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final String categoryLabel;
  final String level;
  final String levelLabel;
  final String courseName;
  final String requiredPlanTier;
  final String accessLabel;
  final int durationSeconds;
  final int durationMinutes;
  final String status;
  final String statusLabel;
  final bool instructorConfirmed;
  final bool participantConsentVerified;
  final String? fileUrl;
  final String? createdAt;
  final String? message;

  const YogaLibraryItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.categoryLabel,
    required this.level,
    required this.levelLabel,
    required this.courseName,
    required this.requiredPlanTier,
    required this.accessLabel,
    required this.durationSeconds,
    required this.durationMinutes,
    required this.status,
    required this.statusLabel,
    required this.instructorConfirmed,
    required this.participantConsentVerified,
    this.fileUrl,
    this.createdAt,
    this.message,
  });

  factory YogaLibraryItemModel.fromJson(dynamic json) {
    final map =
        json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final url = map['file_url']?.toString().trim();
    final created = map['created_at']?.toString().trim();
    final msg = map['message']?.toString().trim();
    final cat = map['category']?.toString().trim() ?? '';
    final catLabel = map['category_label']?.toString().trim() ?? '';
    final lvl = map['level']?.toString().trim() ?? '';
    final lvlLabel = map['level_label']?.toString().trim() ?? '';
    final rawStatus = map['status']?.toString().trim().toUpperCase() ?? '';
    final rawStatusLabel = map['status_label']?.toString().trim() ?? '';

    return YogaLibraryItemModel(
      id: _asInt(map['id']),
      title: map['title']?.toString().trim() ?? '',
      description: map['description']?.toString().trim() ?? '',
      category: cat,
      categoryLabel: catLabel.isNotEmpty ? catLabel : cat,
      level: lvl,
      levelLabel: lvlLabel.isNotEmpty ? lvlLabel : lvl,
      courseName: map['course_name']?.toString().trim() ?? '',
      requiredPlanTier: map['required_plan_tier']?.toString().trim() ?? '',
      accessLabel: map['access_label']?.toString().trim() ?? '',
      durationSeconds: _asInt(map['duration_seconds']),
      durationMinutes: _asInt(map['duration_minutes']),
      status: rawStatus,
      statusLabel: rawStatusLabel,
      instructorConfirmed: map['instructor_confirmed'] == true,
      participantConsentVerified: map['participant_consent_verified'] == true,
      fileUrl: url != null && url.isNotEmpty ? url : null,
      createdAt: created != null && created.isNotEmpty ? created : null,
      message: msg != null && msg.isNotEmpty ? msg : null,
    );
  }

  YogaContentStatus get contentStatus {
    switch (status.toUpperCase()) {
      case 'PUBLISHED':
        return YogaContentStatus.published;
      case 'PENDING_APPROVAL':
      case 'IN_REVIEW':
        return YogaContentStatus.inReview;
      default:
        return YogaContentStatus.draft;
    }
  }

  String get displayStatusLabel {
    if (statusLabel.isNotEmpty) return statusLabel;
    return switch (contentStatus) {
      YogaContentStatus.draft => 'Draft',
      YogaContentStatus.inReview => 'In review',
      YogaContentStatus.published => 'Published',
    };
  }

  String get metaLine {
    final parts = <String>[];
    if (durationMinutes > 0) parts.add('$durationMinutes min');
    if (categoryLabel.isNotEmpty) parts.add(categoryLabel);
    if (levelLabel.isNotEmpty) parts.add(levelLabel);
    return parts.join(' • ');
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
