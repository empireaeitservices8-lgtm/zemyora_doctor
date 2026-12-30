import 'package:zemyora_doctor/features/wellness/home/model/wellness_home_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessHomeRepository {
  final WebAPIService _apiService;

  WellnessHomeRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessHomeModel> getHome({
    Function(AppError error)? onError,
    Function(WellnessHomeModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessHomeModel>(
      methodToCall: _apiService.dio.get(urlWellnessHome),
      converter: (data) => WellnessHomeModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
