class SupportTicketModel {
  final int? id;
  final String subject;
  final String message;
  final String status;
  final String createdAt;

  const SupportTicketModel({
    this.id,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory SupportTicketModel.fromJson(Map<dynamic, dynamic> json) {
    return SupportTicketModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      subject: json['subject']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'OPEN',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class SupportListResponseModel {
  final int count;
  final List<SupportTicketModel> results;

  const SupportListResponseModel({
    required this.count,
    required this.results,
  });

  factory SupportListResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final raw = json['results'];
    final list = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => SupportTicketModel.fromJson(e))
            .toList()
        : <SupportTicketModel>[];

    return SupportListResponseModel(
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? list.length,
      results: list,
    );
  }
}

class CreateSupportRequestModel {
  final String subject;
  final String message;

  const CreateSupportRequestModel({
    required this.subject,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
        'subject': subject,
        'message': message,
      };
}

class CreateSupportResponseModel {
  final String message;
  final int? id;
  final String subject;
  final String status;
  final String createdAt;

  const CreateSupportResponseModel({
    required this.message,
    this.id,
    required this.subject,
    required this.status,
    required this.createdAt,
  });

  factory CreateSupportResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return CreateSupportResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      subject: json['subject']?.toString() ?? '',
      status: json['status']?.toString() ?? 'OPEN',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}
