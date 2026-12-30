import 'package:zemyora_doctor/features/doctor/otp_login/model/send_otp_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class OtpLoginRepository {
  final WebAPIService _apiService;

  OtpLoginRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<SendOtpResponseModel> sendOtp({
    required SendOtpRequestModel request,
    Function(AppError error)? onError,
    Function(SendOtpResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<SendOtpResponseModel>(
      methodToCall: _apiService.dio.post(
        urlSendOtp,
        data: request.toJson(),
      ),
      converter: (data) => SendOtpResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
