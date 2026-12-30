import 'package:zemyora_doctor/features/doctor/consultation/model/consultation_models.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class ConsultationRepository {
  final WebAPIService _apiService;

  ConsultationRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<SaveConsultationNotesResponseModel> saveNotes({
    required int appointmentId,
    required SaveConsultationNotesRequestModel request,
    Function(AppError error)? onError,
    Function(SaveConsultationNotesResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<SaveConsultationNotesResponseModel>(
      methodToCall: _apiService.dio.put(
        urlDoctorAppointmentNotes(appointmentId),
        data: request.toJson(),
      ),
      converter: (data) => SaveConsultationNotesResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<PrescriptionOptionsModel> getPrescriptionOptions({
    Function(AppError error)? onError,
    Function(PrescriptionOptionsModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<PrescriptionOptionsModel>(
      methodToCall: _apiService.dio.get(urlDoctorPrescriptionOptions),
      converter: (data) => PrescriptionOptionsModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<CreatePrescriptionResponseModel> createPrescription({
    required int patientId,
    required CreatePrescriptionRequestModel request,
    Function(AppError error)? onError,
    Function(CreatePrescriptionResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<CreatePrescriptionResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorPatientPrescriptions(patientId),
        data: request.toJson(),
      ),
      converter: (data) => CreatePrescriptionResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<EndConsultationResponseModel> endConsultation({
    required int appointmentId,
    Function(AppError error)? onError,
    Function(EndConsultationResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<EndConsultationResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorAppointmentEnd(appointmentId),
      ),
      converter: (data) => EndConsultationResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
