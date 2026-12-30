import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_profile_step2_model.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_profile_step2_options_model.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_profile_step3_model.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_setup_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessRegisterRepository {
  final WebAPIService _apiService;

  WellnessRegisterRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessProfileStep2OptionsModel> getProfileStep2Options({
    Function(AppError error)? onError,
    Function(WellnessProfileStep2OptionsModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<WellnessProfileStep2OptionsModel>(
      methodToCall: _apiService.dio.get(urlWellnessProfileStep2Options),
      converter: (data) => WellnessProfileStep2OptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessProfileStep2ResponseModel> saveProfileStep2({
    required WellnessProfileStep2RequestModel request,
    Function(AppError error)? onError,
    Function(WellnessProfileStep2ResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<WellnessProfileStep2ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlWellnessProfileStep2,
        data: request.toJson(),
      ),
      converter: (data) => WellnessProfileStep2ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessProfileStep3ResponseModel> saveProfileStep3({
    required WellnessProfileStep3RequestModel request,
    Function(AppError error)? onError,
    Function(WellnessProfileStep3ResponseModel response)? onSuccess,
  }) async {
    final formData = await request.toFormData();
    return _apiService.executeAPI<WellnessProfileStep3ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlWellnessProfileStep3,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      converter: (data) => WellnessProfileStep3ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessSetupResponseModel> saveCoachingSetup({
    required WellnessSetupRequestModel request,
    bool includeToken = false,
    Function(AppError error)? onError,
    Function(WellnessSetupResponseModel response)? onSuccess,
  }) async {
    if (includeToken) {
      await _apiService.initTokenToHeader();
    }
    return _apiService.executeAPI<WellnessSetupResponseModel>(
      methodToCall: _apiService.dio.post(
        urlWellnessSetup,
        data: request.toJson(),
      ),
      converter: (data) => WellnessSetupResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
