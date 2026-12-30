import 'dart:io';

import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/yoga/live_class/model/yoga_lobby_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaLiveClassRepository {
  final WebAPIService _apiService;

  YogaLiveClassRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaLobbyModel> getSessionLobby({
    required int sessionId,
    Function(AppError error)? onError,
    Function(YogaLobbyModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaLobbyModel>(
      methodToCall: _apiService.dio.get(urlYogaSessionLobby(sessionId)),
      converter: (data) => YogaLobbyModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaStartLiveClassResponse> startLiveClass({
    required int sessionId,
    Function(AppError error)? onError,
    Function(YogaStartLiveClassResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaStartLiveClassResponse>(
      methodToCall: _apiService.dio.post(urlYogaSessionStart(sessionId)),
      converter: (data) => YogaStartLiveClassResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaRecordingResponse> toggleSessionRecording({
    required int sessionId,
    required bool isRecording,
    Function(AppError error)? onError,
    Function(YogaRecordingResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaRecordingResponse>(
      methodToCall: _apiService.dio.post(
        urlYogaSessionRecording(sessionId),
        data: {'is_recording': isRecording},
      ),
      converter: (data) => YogaRecordingResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaEndSessionResponse> endLiveClass({
    required int sessionId,
    Function(AppError error)? onError,
    Function(YogaEndSessionResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaEndSessionResponse>(
      methodToCall: _apiService.dio.post(urlYogaSessionEnd(sessionId)),
      converter: (data) => YogaEndSessionResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaConfirmRecordingResponse> confirmAndUploadRecording({
    required int sessionId,
    required bool confirmConsent,
    File? recordingFile,
    Function(AppError error)? onError,
    Function(YogaConfirmRecordingResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final fields = <String, dynamic>{
      'confirm_consent': confirmConsent.toString(),
    };
    if (recordingFile != null) {
      final fileName = recordingFile.path.split(Platform.pathSeparator).last;
      fields['recording_file'] = await MultipartFile.fromFile(
        recordingFile.path,
        filename: fileName,
      );
    }

    return _apiService.executeAPI<YogaConfirmRecordingResponse>(
      methodToCall: _apiService.dio.post(
        urlYogaSessionRecordingConfirm(sessionId),
        data: FormData.fromMap(fields),
      ),
      converter: (data) => YogaConfirmRecordingResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
