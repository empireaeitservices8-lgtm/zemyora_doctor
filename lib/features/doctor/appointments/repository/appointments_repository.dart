import 'package:zemyora_doctor/features/doctor/appointments/model/appointment_detail_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/schedule_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/waiting_room_status_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class AppointmentsRepository {
  final WebAPIService _apiService;

  AppointmentsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<ScheduleResponseModel> getSchedule({
    required String date,
    required String tab,
    Function(AppError error)? onError,
    Function(ScheduleResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<ScheduleResponseModel>(
      methodToCall: _apiService.dio.get(
        urlDoctorSchedule,
        queryParameters: {
          'date': date,
          'tab': tab,
        },
      ),
      converter: (data) => ScheduleResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<AppointmentDetailModel> getAppointmentDetail({
    required int appointmentId,
    Function(AppError error)? onError,
    Function(AppointmentDetailModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<AppointmentDetailModel>(
      methodToCall: _apiService.dio.get(
        urlDoctorAppointmentDetail(appointmentId),
      ),
      converter: (data) => AppointmentDetailModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<StartConsultationResponseModel> startConsultation({
    required int appointmentId,
    required StartConsultationRequestModel request,
    Function(AppError error)? onError,
    Function(StartConsultationResponseModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<StartConsultationResponseModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorAppointmentStart(appointmentId),
        data: request.toJson(),
      ),
      converter: (data) => StartConsultationResponseModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<WaitingRoomStatusModel> getWaitingRoomStatus({
    required int appointmentId,
    Function(AppError error)? onError,
    Function(WaitingRoomStatusModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WaitingRoomStatusModel>(
      methodToCall: _apiService.dio.post(
        urlDoctorAppointmentWaitingRoom(appointmentId),
      ),
      converter: (data) => WaitingRoomStatusModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
