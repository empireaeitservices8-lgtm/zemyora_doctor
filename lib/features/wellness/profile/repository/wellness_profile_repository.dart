import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/wellness/profile/model/wellness_profile_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class WellnessProfileRepository {
  final WebAPIService _apiService;

  WellnessProfileRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WellnessProfileModel> getProfile({
    Function(AppError error)? onError,
    Function(WellnessProfileModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WellnessProfileModel>(
      methodToCall: _apiService.dio.get(urlWellnessProfile),
      converter: (data) => WellnessProfileModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WellnessProfileModel> updateProfile({
    required String fullName,
    required String email,
    required String gender,
    required String country,
    required String state,
    required String city,
    required List<String> languagesSpoken,
    File? profilePhoto,
    Function(AppError error)? onError,
    Function(WellnessProfileModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final Future<Response<dynamic>> call;
    if (profilePhoto != null) {
      final fileName = profilePhoto.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'full_name': fullName,
        'email': email,
        'gender': gender,
        'country': country,
        'state': state,
        'city': city,
        'languages_spoken': jsonEncode(languagesSpoken),
        'profile_photo': await MultipartFile.fromFile(
          profilePhoto.path,
          filename: fileName,
        ),
      });
      call = _apiService.dio.patch(
        urlWellnessProfile,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
    } else {
      call = _apiService.dio.patch(
        urlWellnessProfile,
        data: {
          'full_name': fullName,
          'email': email,
          'gender': gender,
          'country': country,
          'state': state,
          'city': city,
          'languages_spoken': languagesSpoken,
        },
      );
    }

    return _apiService.executeAPI<WellnessProfileModel>(
      methodToCall: call,
      converter: (data) => WellnessProfileModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<Map<dynamic, dynamic>> signOut({
    Function(AppError error)? onError,
    Function(Map<dynamic, dynamic> response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<Map<dynamic, dynamic>>(
      methodToCall: _apiService.dio.post(urlDoctorLogout),
      converter: (data) => data,
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<Map<dynamic, dynamic>> submitSupportRequest({
    required String topic,
    required String message,
    Function(AppError error)? onError,
    Function(Map<dynamic, dynamic> response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<Map<dynamic, dynamic>>(
      methodToCall: _apiService.dio.post(
        urlWellnessSupport,
        data: {
          'topic': topic,
          'message': message,
        },
      ),
      converter: (data) => data,
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
