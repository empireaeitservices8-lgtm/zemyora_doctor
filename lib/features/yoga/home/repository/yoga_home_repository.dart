import 'package:zemyora_doctor/features/yoga/home/model/yoga_home_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaHomeRepository {
  final WebAPIService _apiService;

  YogaHomeRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaHomeResponseModel> getYogaHome({
    Function(AppError error)? onError,
    Function(YogaHomeResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaHomeResponseModel>(
      methodToCall: _apiService.dio.get(urlYogaHome),
      converter: (data) => YogaHomeResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
