import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/yoga/profile/model/yoga_credentials_model.dart';
import 'package:zemyora_doctor/features/yoga/profile/model/yoga_personal_details_model.dart';
import 'package:zemyora_doctor/features/yoga/profile/model/yoga_preferences_model.dart';
import 'package:zemyora_doctor/features/yoga/profile/model/yoga_teaching_settings_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaProfileRepository {
  final WebAPIService _apiService;

  YogaProfileRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaPersonalDetailsModel> getPersonalDetails({
    Function(AppError error)? onError,
    Function(YogaPersonalDetailsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaPersonalDetailsModel>(
      methodToCall: _apiService.dio.get(urlYogaProfileStep1),
      converter: (data) => YogaPersonalDetailsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaPersonalDetailsModel> updatePersonalDetails({
    required String fullName,
    required String gender,
    required String country,
    required String state,
    required String city,
    required String email,
    required List<String> languagesSpoken,
    File? profilePhoto,
    Function(AppError error)? onError,
    Function(YogaPersonalDetailsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final dynamic payload;
    if (profilePhoto != null) {
      final fileName = profilePhoto.path.split(Platform.pathSeparator).last;
      payload = FormData.fromMap({
        'full_name': fullName,
        'gender': gender,
        'country': country,
        'state': state,
        'city': city,
        'email': email,
        'languages_spoken': jsonEncode(languagesSpoken),
        'profile_photo': await MultipartFile.fromFile(
          profilePhoto.path,
          filename: fileName,
        ),
      });
    } else {
      payload = {
        'full_name': fullName,
        'gender': gender,
        'country': country,
        'state': state,
        'city': city,
        'email': email,
        'languages_spoken': languagesSpoken,
      };
    }

    return _apiService.executeAPI<YogaPersonalDetailsModel>(
      methodToCall: _apiService.dio.patch(
        urlYogaProfileStep1,
        data: payload,
      ),
      converter: (data) => YogaPersonalDetailsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaCredentialsModel> getCredentials({
    Function(AppError error)? onError,
    Function(YogaCredentialsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaCredentialsModel>(
      methodToCall: _apiService.dio.get(urlYogaCredentials),
      converter: (data) => YogaCredentialsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaCredentialsModel> saveCredentials({
    required String primaryQualification,
    required String specialisations,
    required String certificateName,
    required String issuingInstitute,
    String certificateId = '',
    String yearOfCompletion = '',
    required bool detailsConfirmed,
    File? teachingCertificate,
    File? additionalCertificate,
    Function(AppError error)? onError,
    Function(YogaCredentialsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final fields = <String, dynamic>{
      'primary_qualification': primaryQualification,
      'specialisations': specialisations,
      'certificate_name': certificateName,
      'issuing_institute': issuingInstitute,
      'certificate_id': certificateId,
      if (yearOfCompletion.isNotEmpty) 'year_of_completion': yearOfCompletion,
      'details_confirmed': detailsConfirmed.toString(),
    };

    if (teachingCertificate != null) {
      final fileName =
          teachingCertificate.path.split(Platform.pathSeparator).last;
      fields['teaching_certificate'] = await MultipartFile.fromFile(
        teachingCertificate.path,
        filename: fileName,
      );
    }

    if (additionalCertificate != null) {
      final fileName =
          additionalCertificate.path.split(Platform.pathSeparator).last;
      fields['additional_certificate'] = await MultipartFile.fromFile(
        additionalCertificate.path,
        filename: fileName,
      );
    }

    return _apiService.executeAPI<YogaCredentialsModel>(
      methodToCall: _apiService.dio.post(
        urlYogaCredentials,
        data: FormData.fromMap(fields),
      ),
      converter: (data) => YogaCredentialsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaTeachingSettingsModel> getTeachingSettings({
    Function(AppError error)? onError,
    Function(YogaTeachingSettingsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaTeachingSettingsModel>(
      methodToCall: _apiService.dio.get(urlYogaTeachingSettings),
      converter: (data) => YogaTeachingSettingsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaTeachingSettingsModel> saveTeachingSettings({
    required num groupFeeInr,
    required num individualFeeInr,
    required num groupFeeUsd,
    required num individualFeeUsd,
    required List<String> workingDays,
    required String startTime,
    required String endTime,
    required int slotDurationMinutes,
    required int bufferMinutes,
    required String timezone,
    Function(AppError error)? onError,
    Function(YogaTeachingSettingsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaTeachingSettingsModel>(
      methodToCall: _apiService.dio.post(
        urlYogaTeachingSettings,
        data: {
          'group_fee_inr': groupFeeInr,
          'individual_fee_inr': individualFeeInr,
          'group_fee_usd': groupFeeUsd,
          'individual_fee_usd': individualFeeUsd,
          'working_days': workingDays,
          'start_time': startTime,
          'end_time': endTime,
          'slot_duration_minutes': slotDurationMinutes,
          'buffer_minutes': bufferMinutes,
          'timezone': timezone,
        },
      ),
      converter: (data) => YogaTeachingSettingsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaPreferencesModel> getPreferences({
    Function(AppError error)? onError,
    Function(YogaPreferencesModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaPreferencesModel>(
      methodToCall: _apiService.dio.get(urlYogaPreferences),
      converter: (data) => YogaPreferencesModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaPreferencesModel> savePreferences({
    required String language,
    required bool classReminders,
    required bool newBookings,
    required bool libraryUpdates,
    Function(AppError error)? onError,
    Function(YogaPreferencesModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaPreferencesModel>(
      methodToCall: _apiService.dio.post(
        urlYogaPreferences,
        data: {
          'language': language,
          'class_reminders': classReminders,
          'new_bookings': newBookings,
          'library_updates': libraryUpdates,
        },
      ),
      converter: (data) => YogaPreferencesModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<Map<String, dynamic>> sendSupportRequest({
    required String topic,
    required String message,
    Function(AppError error)? onError,
    Function(Map<String, dynamic> response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<Map<String, dynamic>>(
      methodToCall: _apiService.dio.post(
        urlYogaSupport,
        data: {
          'topic': topic,
          'message': message,
        },
      ),
      converter: (data) =>
          data is Map<String, dynamic> ? data : <String, dynamic>{},
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<Map<String, dynamic>> signOut({
    Function(AppError error)? onError,
    Function(Map<String, dynamic> response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<Map<String, dynamic>>(
      methodToCall: _apiService.dio.post(urlDoctorLogout),
      converter: (data) =>
          data is Map<String, dynamic> ? data : <String, dynamic>{},
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
