import 'package:zemyora_doctor/features/wellness/plans/model/wellness_client_plan_model.dart';
import 'package:zemyora_doctor/features/wellness/plans/model/wellness_plan_requests_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessPlansRepository {
  final WebAPIService _apiService;

  WellnessPlansRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessPlanRequestsResponseModel> getPlanRequests({
    Function(AppError error)? onError,
    Function(WellnessPlanRequestsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessPlanRequestsResponseModel>(
      methodToCall: _apiService.dio.get(urlWellnessPlanRequests),
      converter: (data) => WellnessPlanRequestsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessSavePlanResponseModel> saveClientPlan({
    required int clientId,
    required WellnessSavePlanRequestModel request,
    Function(AppError error)? onError,
    Function(WellnessSavePlanResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessSavePlanResponseModel>(
      methodToCall: _apiService.dio.patch(
        urlWellnessClientPlan(clientId),
        data: request.toJson(),
      ),
      converter: (data) => WellnessSavePlanResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
