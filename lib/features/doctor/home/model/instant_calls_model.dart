class InstantCallsRequestModel {
  final bool acceptingInstantCalls;

  const InstantCallsRequestModel({
    required this.acceptingInstantCalls,
  });

  Map<String, dynamic> toJson() => {
        'accepting_instant_calls': acceptingInstantCalls,
      };
}

class InstantCallsResponseModel {
  final String message;
  final bool? acceptingInstantCalls;

  const InstantCallsResponseModel({
    required this.message,
    this.acceptingInstantCalls,
  });

  factory InstantCallsResponseModel.fromJson(Map<dynamic, dynamic> json) {
    return InstantCallsResponseModel(
      message: json['message']?.toString() ?? '',
      acceptingInstantCalls: json['accepting_instant_calls'] is bool
          ? json['accepting_instant_calls'] as bool
          : null,
    );
  }
}
