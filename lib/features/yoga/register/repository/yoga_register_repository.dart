import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_fees_availability_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step2_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step2_options_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step3_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step4_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step4_options_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaRegisterRepository {
  final WebAPIService _apiService;

  YogaRegisterRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaProfileStep2OptionsModel> getProfileStep2Options({
    Function(AppError error)? onError,
    Function(YogaProfileStep2OptionsModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<YogaProfileStep2OptionsModel>(
      methodToCall: _apiService.dio.get(urlYogaProfileStep2Options),
      converter: (data) => YogaProfileStep2OptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaProfileStep2ResponseModel> saveProfileStep2({
    required YogaProfileStep2RequestModel request,
    Function(AppError error)? onError,
    Function(YogaProfileStep2ResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<YogaProfileStep2ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlYogaProfileStep2,
        data: request.toJson(),
      ),
      converter: (data) => YogaProfileStep2ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaProfileStep3ResponseModel> saveProfileStep3({
    required YogaProfileStep3RequestModel request,
    Function(AppError error)? onError,
    Function(YogaProfileStep3ResponseModel response)? onSuccess,
  }) async {
    final formData = await request.toFormData();
    return _apiService.executeAPI<YogaProfileStep3ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlYogaProfileStep3,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      converter: (data) => YogaProfileStep3ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaProfileStep4OptionsModel> getProfileStep4Options({
    Function(AppError error)? onError,
    Function(YogaProfileStep4OptionsModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<YogaProfileStep4OptionsModel>(
      methodToCall: _apiService.dio.get(urlYogaProfileStep4Options),
      converter: (data) => YogaProfileStep4OptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaProfileStep4ResponseModel> saveProfileStep4({
    required YogaProfileStep4RequestModel request,
    Function(AppError error)? onError,
    Function(YogaProfileStep4ResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<YogaProfileStep4ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlYogaProfileStep4,
        data: request.toJson(),
      ),
      converter: (data) => YogaProfileStep4ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaFeesResponseModel> saveYogaFees({
    required YogaFeesRequestModel request,
    bool includeToken = false,
    Function(AppError error)? onError,
    Function(YogaFeesResponseModel response)? onSuccess,
  }) async {
    if (includeToken) {
      await _apiService.initTokenToHeader();
    }
    return _apiService.executeAPI<YogaFeesResponseModel>(
      methodToCall: _apiService.dio.post(
        urlYogaFees,
        data: request.toJson(),
      ),
      converter: (data) => YogaFeesResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaAvailabilityResponseModel> saveYogaAvailability({
    required YogaAvailabilityRequestModel request,
    bool includeToken = false,
    Function(AppError error)? onError,
    Function(YogaAvailabilityResponseModel response)? onSuccess,
  }) async {
    if (includeToken) {
      await _apiService.initTokenToHeader();
    }
    return _apiService.executeAPI<YogaAvailabilityResponseModel>(
      methodToCall: _apiService.dio.post(
        urlYogaAvailability,
        data: request.toJson(),
      ),
      converter: (data) => YogaAvailabilityResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
