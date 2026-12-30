import 'package:zemyora_doctor/features/doctor/home/model/home_dashboard_model.dart';
import 'package:zemyora_doctor/features/doctor/home/model/instant_calls_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class HomeRepository {
  final WebAPIService _apiService;

  HomeRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<HomeDashboardModel> getHomeDashboard({
    Function(AppError error)? onError,
    Function(HomeDashboardModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<HomeDashboardModel>(
      methodToCall: _apiService.dio.get(urlDoctorHome),
      converter: (data) => HomeDashboardModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<InstantCallsResponseModel> updateInstantCalls({
    required InstantCallsRequestModel request,
    Function(AppError error)? onError,
    Function(InstantCallsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<InstantCallsResponseModel>(
      methodToCall: _apiService.dio.patch(
        urlDoctorInstantCalls,
        data: request.toJson(),
      ),
      converter: (data) => InstantCallsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
