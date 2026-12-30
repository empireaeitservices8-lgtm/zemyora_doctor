import 'package:zemyora_doctor/features/wellness/home/model/wellness_home_model.dart';

class WellnessCheckinReviewRequestModel {
  final String coachFeedback;
  final String nextCheckinDate;

  const WellnessCheckinReviewRequestModel({
    required this.coachFeedback,
    required this.nextCheckinDate,
  });

  Map<String, dynamic> toJson() => {
        'coach_feedback': coachFeedback,
        'next_checkin_date': nextCheckinDate,
      };
}

class WellnessCheckinReviewResponseModel {
  final String message;
  final WellnessCheckinReadyModel checkin;

  const WellnessCheckinReviewResponseModel({
    required this.message,
    required this.checkin,
  });

  factory WellnessCheckinReviewResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    return WellnessCheckinReviewResponseModel(
      message: json['message']?.toString() ?? '',
      checkin: WellnessCheckinReadyModel.fromJson(json),
    );
  }
}
