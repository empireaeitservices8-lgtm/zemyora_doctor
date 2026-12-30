import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/doctor/register/model/doctor_availability_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/doctor_fees_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step1_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step2_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step2_options_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step3_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step3_options_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step4_model.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step4_options_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class RegisterRepository {
  final WebAPIService _apiService;

  RegisterRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<ProfileStep1ResponseModel> saveProfileStep1({
    required ProfileStep1RequestModel request,
    Function(AppError error)? onError,
    Function(ProfileStep1ResponseModel response)? onSuccess,
  }) async {
    final formData = await request.toFormData();
    return _apiService.executeAPI<ProfileStep1ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlProfileStep1,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      converter: (data) => ProfileStep1ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfileStep2OptionsModel> getProfileStep2Options({
    Function(AppError error)? onError,
    Function(ProfileStep2OptionsModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<ProfileStep2OptionsModel>(
      methodToCall: _apiService.dio.get(urlProfileStep2Options),
      converter: (data) => ProfileStep2OptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfileStep2ResponseModel> saveProfileStep2({
    required ProfileStep2RequestModel request,
    Function(AppError error)? onError,
    Function(ProfileStep2ResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<ProfileStep2ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlProfileStep2,
        data: request.toJson(),
      ),
      converter: (data) => ProfileStep2ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfileStep3OptionsModel> getProfileStep3Options({
    Function(AppError error)? onError,
    Function(ProfileStep3OptionsModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<ProfileStep3OptionsModel>(
      methodToCall: _apiService.dio.get(urlProfileStep3Options),
      converter: (data) => ProfileStep3OptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfileStep3ResponseModel> saveProfileStep3({
    required ProfileStep3RequestModel request,
    Function(AppError error)? onError,
    Function(ProfileStep3ResponseModel response)? onSuccess,
  }) async {
    final formData = await request.toFormData();
    return _apiService.executeAPI<ProfileStep3ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlProfileStep3,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      converter: (data) => ProfileStep3ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfileStep4OptionsModel> getProfileStep4Options({
    Function(AppError error)? onError,
    Function(ProfileStep4OptionsModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<ProfileStep4OptionsModel>(
      methodToCall: _apiService.dio.get(urlProfileStep4Options),
      converter: (data) => ProfileStep4OptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfileStep4ResponseModel> saveProfileStep4({
    required ProfileStep4RequestModel request,
    Function(AppError error)? onError,
    Function(ProfileStep4ResponseModel response)? onSuccess,
  }) {
    return _apiService.executeAPI<ProfileStep4ResponseModel>(
      methodToCall: _apiService.dio.post(
        urlProfileStep4,
        data: request.toJson(),
      ),
      converter: (data) => ProfileStep4ResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<DoctorFeesResponseModel> saveDoctorFees({
    required DoctorFeesRequestModel request,
    bool includeToken = false,
    Function(AppError error)? onError,
    Function(DoctorFeesResponseModel response)? onSuccess,
  }) async {
    if (includeToken) {
      await _apiService.initTokenToHeader();
    }
    return _apiService.executeAPI<DoctorFeesResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorFees,
        data: request.toJson(),
      ),
      converter: (data) => DoctorFeesResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<DoctorAvailabilityResponseModel> saveDoctorAvailability({
    required DoctorAvailabilityRequestModel request,
    bool includeToken = false,
    Function(AppError error)? onError,
    Function(DoctorAvailabilityResponseModel response)? onSuccess,
  }) async {
    if (includeToken) {
      await _apiService.initTokenToHeader();
    }
    return _apiService.executeAPI<DoctorAvailabilityResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorAvailability,
        data: request.toJson(),
      ),
      converter: (data) => DoctorAvailabilityResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
