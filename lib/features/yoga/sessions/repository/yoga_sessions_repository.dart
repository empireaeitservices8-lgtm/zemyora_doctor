import 'dart:io';

import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaSessionsRepository {
  final WebAPIService _apiService;

  YogaSessionsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaSessionsListResponse> getYogaSessions({
    required String status,
    required String date,
    required String month,
    Function(AppError error)? onError,
    Function(YogaSessionsListResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaSessionsListResponse>(
      methodToCall: _apiService.dio.get(
        urlYogaSessions,
        queryParameters: {
          'status': status,
          'date': date,
          'month': month,
        },
      ),
      converter: (data) => YogaSessionsListResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaSessionModel> getYogaSessionDetail({
    required int id,
    Function(AppError error)? onError,
    Function(YogaSessionModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaSessionModel>(
      methodToCall: _apiService.dio.get(urlYogaSessionDetail(id)),
      converter: (data) => YogaSessionModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaSessionParticipantsResponse> getYogaSessionParticipants({
    required int sessionId,
    Function(AppError error)? onError,
    Function(YogaSessionParticipantsResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaSessionParticipantsResponse>(
      methodToCall: _apiService.dio.get(urlYogaSessionParticipants(sessionId)),
      converter: (data) => YogaSessionParticipantsResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaSessionModel> createYogaSession({
    required String title,
    required String category,
    required String level,
    required String sessionFormat,
    required String startAtUtc,
    required int durationMinutes,
    required int capacity,
    required num feeAmount,
    String currency = 'INR',
    required String description,
    File? coverImage,
    Function(AppError error)? onError,
    Function(YogaSessionModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final dynamic payload;
    if (coverImage != null) {
      final fileName = coverImage.path.split(Platform.pathSeparator).last;
      payload = FormData.fromMap({
        'title': title,
        'category': category,
        'level': level,
        'session_format': sessionFormat,
        'start_at_utc': startAtUtc,
        'duration_minutes': durationMinutes,
        'capacity': capacity,
        'fee_amount': feeAmount,
        'currency': currency,
        'description': description,
        'thumbnail': await MultipartFile.fromFile(
          coverImage.path,
          filename: fileName,
        ),
      });
    } else {
      payload = {
        'title': title,
        'category': category,
        'level': level,
        'session_format': sessionFormat,
        'start_at_utc': startAtUtc,
        'duration_minutes': durationMinutes,
        'capacity': capacity,
        'fee_amount': feeAmount,
        'currency': currency,
        'description': description,
      };
    }

    return _apiService.executeAPI<YogaSessionModel>(
      methodToCall: _apiService.dio.post(
        urlYogaSessions,
        data: payload,
      ),
      converter: (data) => YogaSessionModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaSessionModel> updateYogaSession({
    required int id,
    required String title,
    required String category,
    required String level,
    required String sessionFormat,
    required String startAtUtc,
    required int durationMinutes,
    required int capacity,
    required num feeAmount,
    String currency = 'INR',
    required String description,
    File? coverImage,
    Function(AppError error)? onError,
    Function(YogaSessionModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final dynamic payload;
    if (coverImage != null) {
      final fileName = coverImage.path.split(Platform.pathSeparator).last;
      payload = FormData.fromMap({
        'title': title,
        'category': category,
        'level': level,
        'session_format': sessionFormat,
        'start_at_utc': startAtUtc,
        'duration_minutes': durationMinutes,
        'capacity': capacity,
        'fee_amount': feeAmount,
        'currency': currency,
        'description': description,
        'thumbnail': await MultipartFile.fromFile(
          coverImage.path,
          filename: fileName,
        ),
      });
    } else {
      payload = {
        'title': title,
        'category': category,
        'level': level,
        'session_format': sessionFormat,
        'start_at_utc': startAtUtc,
        'duration_minutes': durationMinutes,
        'capacity': capacity,
        'fee_amount': feeAmount,
        'currency': currency,
        'description': description,
      };
    }

    return _apiService.executeAPI<YogaSessionModel>(
      methodToCall: _apiService.dio.patch(
        urlYogaSessionDetail(id),
        data: payload,
      ),
      converter: (data) => YogaSessionModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
