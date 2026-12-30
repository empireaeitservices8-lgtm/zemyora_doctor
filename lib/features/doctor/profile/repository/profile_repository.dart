import 'package:dio/dio.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/consultation_settings_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/doctor_profile_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/earnings_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/edit_profile_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/notification_preferences_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/professional_credentials_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class ProfileRepository {
  final WebAPIService _apiService;

  ProfileRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<DoctorProfileModel> getDoctorProfile({
    Function(AppError error)? onError,
    Function(DoctorProfileModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<DoctorProfileModel>(
      methodToCall: _apiService.dio.get(urlDoctorProfile),
      converter: (data) => DoctorProfileModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<EditProfileResponseModel> editDoctorProfile({
    required EditProfileRequestModel request,
    Function(AppError error)? onError,
    Function(EditProfileResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    final hasPhoto = request.profilePhoto != null;
    final dynamic payload =
        hasPhoto ? await request.toFormData() : request.toJson();

    return _apiService.executeAPI<EditProfileResponseModel>(
      methodToCall: _apiService.dio.put(
        urlDoctorProfileEdit,
        data: payload,
        options: hasPhoto
            ? Options(contentType: 'multipart/form-data')
            : null,
      ),
      converter: (data) => EditProfileResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfessionalCredentialsModel> getDoctorCredentials({
    Function(AppError error)? onError,
    Function(ProfessionalCredentialsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<ProfessionalCredentialsModel>(
      methodToCall: _apiService.dio.get(urlDoctorCredentials),
      converter: (data) => ProfessionalCredentialsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<CredentialsOptionsModel> getDoctorCredentialsOptions({
    Function(AppError error)? onError,
    Function(CredentialsOptionsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<CredentialsOptionsModel>(
      methodToCall: _apiService.dio.get(urlDoctorCredentialsOptions),
      converter: (data) => CredentialsOptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ProfessionalCredentialsModel> updateDoctorCredentials({
    required UpdateCredentialsRequestModel request,
    Function(AppError error)? onError,
    Function(ProfessionalCredentialsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    final hasFiles = request.hasFiles;
    final dynamic payload =
        hasFiles ? await request.toFormData() : request.toJson();

    return _apiService.executeAPI<ProfessionalCredentialsModel>(
      methodToCall: _apiService.dio.put(
        urlDoctorCredentials,
        data: payload,
        options: hasFiles
            ? Options(contentType: 'multipart/form-data')
            : null,
      ),
      converter: (data) => ProfessionalCredentialsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<EarningsResponseModel> getDoctorEarnings({
    Function(AppError error)? onError,
    Function(EarningsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<EarningsResponseModel>(
      methodToCall: _apiService.dio.get(urlDoctorEarnings),
      converter: (data) => EarningsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ConsultationSettingsModel> getConsultationSettings({
    Function(AppError error)? onError,
    Function(ConsultationSettingsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<ConsultationSettingsModel>(
      methodToCall: _apiService.dio.get(urlDoctorConsultationSettings),
      converter: (data) => ConsultationSettingsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<ConsultationSettingsModel> saveConsultationSettings({
    required ConsultationSettingsModel request,
    Function(AppError error)? onError,
    Function(ConsultationSettingsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<ConsultationSettingsModel>(
      methodToCall: _apiService.dio.patch(
        urlDoctorConsultationSettings,
        data: request.toJson(),
      ),
      converter: (data) => ConsultationSettingsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<String> logout({
    Function(AppError error)? onError,
    Function(String message)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<String>(
      methodToCall: _apiService.dio.post(urlDoctorLogout),
      converter: (data) =>
          data['message']?.toString() ?? 'Signed out successfully.',
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<NotificationPreferencesModel> getNotificationPreferences({
    Function(AppError error)? onError,
    Function(NotificationPreferencesModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<NotificationPreferencesModel>(
      methodToCall: _apiService.dio.get(urlDoctorNotificationPreferences),
      converter: (data) => NotificationPreferencesModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<NotificationPreferencesModel> saveNotificationPreferences({
    required NotificationPreferencesModel request,
    Function(AppError error)? onError,
    Function(NotificationPreferencesModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<NotificationPreferencesModel>(
      methodToCall: _apiService.dio.patch(
        urlDoctorNotificationPreferences,
        data: request.toJson(),
      ),
      converter: (data) => NotificationPreferencesModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
