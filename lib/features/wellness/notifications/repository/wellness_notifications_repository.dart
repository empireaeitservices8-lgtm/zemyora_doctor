import 'package:zemyora_doctor/features/wellness/notifications/model/wellness_notifications_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessNotificationsRepository {
  final WebAPIService _apiService;

  WellnessNotificationsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessNotificationsResponseModel> getNotifications({
    Function(AppError error)? onError,
    Function(WellnessNotificationsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessNotificationsResponseModel>(
      methodToCall: _apiService.dio.get(urlWellnessNotifications),
      converter: (data) => WellnessNotificationsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
