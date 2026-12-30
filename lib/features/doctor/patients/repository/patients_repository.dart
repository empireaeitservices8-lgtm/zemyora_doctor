import 'package:zemyora_doctor/features/doctor/patients/model/patient_consultations_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patient_detail_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patient_medical_history_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patient_reports_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/model/patients_list_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class PatientsRepository {
  final WebAPIService _apiService;

  PatientsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<PatientsListResponseModel> getPatients({
    required String tab,
    String? search,
    Function(AppError error)? onError,
    Function(PatientsListResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    final queryParams = <String, dynamic>{'tab': tab};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    return _apiService.executeAPI<PatientsListResponseModel>(
      methodToCall: _apiService.dio.get(
        urlDoctorPatients,
        queryParameters: queryParams,
      ),
      converter: (data) => PatientsListResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<PatientDetailModel> getPatientDetail({
    required int patientId,
    Function(AppError error)? onError,
    Function(PatientDetailModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<PatientDetailModel>(
      methodToCall: _apiService.dio.get(urlDoctorPatientDetail(patientId)),
      converter: (data) => PatientDetailModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<PatientMedicalHistoryModel> getPatientMedicalHistory({
    required int patientId,
    Function(AppError error)? onError,
    Function(PatientMedicalHistoryModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<PatientMedicalHistoryModel>(
      methodToCall: _apiService.dio.get(
        urlDoctorPatientMedicalHistory(patientId),
      ),
      converter: (data) => PatientMedicalHistoryModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<PatientReportsResponseModel> getPatientReports({
    required int patientId,
    Function(AppError error)? onError,
    Function(PatientReportsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<PatientReportsResponseModel>(
      methodToCall: _apiService.dio.get(urlDoctorPatientReports(patientId)),
      converter: (data) => PatientReportsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<PatientConsultationsResponseModel> getPatientConsultations({
    required int patientId,
    required String tab,
    Function(AppError error)? onError,
    Function(PatientConsultationsResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<PatientConsultationsResponseModel>(
      methodToCall: _apiService.dio.get(
        urlDoctorPatientConsultations(patientId),
        queryParameters: {'tab': tab},
      ),
      converter: (data) => PatientConsultationsResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
