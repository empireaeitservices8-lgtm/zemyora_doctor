import 'package:zemyora_doctor/features/wellness/schedule/model/wellness_schedule_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessScheduleRepository {
  final WebAPIService _apiService;

  WellnessScheduleRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessScheduleResponseModel> getSchedule({
    required String month,
    required String date,
    Function(AppError error)? onError,
    Function(WellnessScheduleResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessScheduleResponseModel>(
      methodToCall: _apiService.dio.get(
        urlWellnessSchedule,
        queryParameters: {
          'month': month,
          'date': date,
        },
      ),
      converter: (data) => WellnessScheduleResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
