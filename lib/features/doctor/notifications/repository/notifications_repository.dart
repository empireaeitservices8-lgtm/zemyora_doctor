import 'package:zemyora_doctor/features/doctor/notifications/model/notification_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class NotificationsRepository {
  final WebAPIService _apiService;

  NotificationsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<NotificationsListResponseModel> getNotifications({
    Function(AppError error)? onError,
    Function(NotificationsListResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<NotificationsListResponseModel>(
      methodToCall: _apiService.dio.get(urlDoctorNotifications),
      converter: (data) => NotificationsListResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<MarkNotificationReadResponseModel> markAsRead({
    required int notificationId,
    Function(AppError error)? onError,
    Function(MarkNotificationReadResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<MarkNotificationReadResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorNotificationRead(notificationId),
      ),
      converter: (data) => MarkNotificationReadResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
