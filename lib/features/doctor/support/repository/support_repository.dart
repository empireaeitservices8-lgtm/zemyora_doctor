import 'package:zemyora_doctor/features/doctor/support/model/support_ticket_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class SupportRepository {
  final WebAPIService _apiService;

  SupportRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<SupportListResponseModel> getSupportTickets({
    Function(AppError error)? onError,
    Function(SupportListResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<SupportListResponseModel>(
      methodToCall: _apiService.dio.get(urlDoctorSupport),
      converter: (data) => SupportListResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<CreateSupportResponseModel> createSupportTicket({
    required CreateSupportRequestModel request,
    Function(AppError error)? onError,
    Function(CreateSupportResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<CreateSupportResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorSupport,
        data: request.toJson(),
      ),
      converter: (data) => CreateSupportResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
