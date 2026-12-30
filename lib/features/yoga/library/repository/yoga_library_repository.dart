import 'dart:io';

import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaLibraryRepository {
  final WebAPIService _apiService;

  YogaLibraryRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaLibraryListResponse> getLibrary({
    required String tab,
    Function(AppError error)? onError,
    Function(YogaLibraryListResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaLibraryListResponse>(
      methodToCall: _apiService.dio.get(
        urlYogaLibrary,
        queryParameters: {'tab': tab},
      ),
      converter: (data) => YogaLibraryListResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLibraryItemModel> getContentDetail({
    required int id,
    Function(AppError error)? onError,
    Function(YogaLibraryItemModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaLibraryItemModel>(
      methodToCall: _apiService.dio.get(urlYogaLibraryDetail(id)),
      converter: (data) => YogaLibraryItemModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLibraryItemModel> uploadContent({
    required String title,
    required String category,
    required String level,
    required String courseName,
    required String access,
    String description = '',
    File? mediaFile,
    Function(AppError error)? onError,
    Function(YogaLibraryItemModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final fields = <String, dynamic>{
      'title': title,
      'category': category,
      'level': level,
      'course_name': courseName,
      'access': access,
      if (description.isNotEmpty) 'description': description,
    };

    if (mediaFile != null) {
      final fileName = mediaFile.path.split(Platform.pathSeparator).last;
      fields['media_file'] = await MultipartFile.fromFile(
        mediaFile.path,
        filename: fileName,
      );
    }

    return _apiService.executeAPI<YogaLibraryItemModel>(
      methodToCall: _apiService.dio.post(
        urlYogaLibrary,
        data: FormData.fromMap(fields),
      ),
      converter: (data) => YogaLibraryItemModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLibraryItemModel> updateContent({
    required int id,
    required String title,
    required String description,
    required String level,
    required String courseName,
    required String access,
    String? category,
    int? durationMinutes,
    Function(AppError error)? onError,
    Function(YogaLibraryItemModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final body = <String, dynamic>{
      'title': title,
      'description': description,
      'level': level,
      'course_name': courseName,
      'access': access,
      if (category != null && category.isNotEmpty) 'category': category,
      if (durationMinutes != null && durationMinutes > 0)
        'duration_minutes': durationMinutes,
    };

    return _apiService.executeAPI<YogaLibraryItemModel>(
      methodToCall: _apiService.dio.patch(
        urlYogaLibraryDetail(id),
        data: body,
      ),
      converter: (data) => YogaLibraryItemModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLibraryItemModel> submitForApproval({
    required int id,
    bool confirmConsent = true,
    Function(AppError error)? onError,
    Function(YogaLibraryItemModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaLibraryItemModel>(
      methodToCall: _apiService.dio.post(
        urlYogaLibrarySubmit(id),
        data: {'confirm_consent': confirmConsent},
      ),
      converter: (data) => YogaLibraryItemModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
