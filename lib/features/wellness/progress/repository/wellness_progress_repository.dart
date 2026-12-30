import 'package:zemyora_doctor/features/wellness/progress/model/wellness_checkin_review_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessProgressRepository {
  final WebAPIService _apiService;

  WellnessProgressRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessCheckinReviewResponseModel> reviewCheckin({
    required int checkinId,
    required WellnessCheckinReviewRequestModel request,
    Function(AppError error)? onError,
    Function(WellnessCheckinReviewResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessCheckinReviewResponseModel>(
      methodToCall: _apiService.dio.post(
        urlWellnessCheckinReview(checkinId),
        data: request.toJson(),
      ),
      converter: (data) => WellnessCheckinReviewResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
