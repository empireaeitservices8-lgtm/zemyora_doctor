import 'package:zemyora_doctor/features/wellness/clients/model/wellness_clients_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessClientsRepository {
  final WebAPIService _apiService;

  WellnessClientsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessClientsResponseModel> getClients({
    String tab = 'ALL',
    String query = '',
    Function(AppError error)? onError,
    Function(WellnessClientsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessClientsResponseModel>(
      methodToCall: _apiService.dio.get(
        urlWellnessClients,
        queryParameters: {
          'tab': tab,
          'q': query,
        },
      ),
      converter: (data) => WellnessClientsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessClientDetailModel> getClientDetail({
    required int clientId,
    Function(AppError error)? onError,
    Function(WellnessClientDetailModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessClientDetailModel>(
      methodToCall: _apiService.dio.get(urlWellnessClientDetail(clientId)),
      converter: (data) => WellnessClientDetailModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessLastSessionDetailResponseModel> getLastSession({
    required int clientId,
    Function(AppError error)? onError,
    Function(WellnessLastSessionDetailResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessLastSessionDetailResponseModel>(
      methodToCall: _apiService.dio.get(urlWellnessClientLastSession(clientId)),
      converter: (data) =>
          WellnessLastSessionDetailResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
