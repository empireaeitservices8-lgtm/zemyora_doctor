import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/doctor/otp_verification/model/verify_otp_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class OtpVerificationRepository {
  final WebAPIService _apiService;

  OtpVerificationRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<VerifyOtpResponseModel> verifyOtp({
    required VerifyOtpRequestModel request,
    Function(AppError error)? onError,
    Function(VerifyOtpResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<VerifyOtpResponseModel>(
      methodToCall: _apiService.dio.post(
        urlVerifyOtp,
        data: request.toJson(),
        options: Options(
          validateStatus: (status) =>
              status != null && ((status >= 200 && status < 300) || status == 403),
        ),
      ),
      converter: (data) => VerifyOtpResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
