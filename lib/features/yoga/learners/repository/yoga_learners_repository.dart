import 'package:zemyora_doctor/features/yoga/learners/model/yoga_learners_model.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/urls.dart';

class YogaLearnersRepository {
  final WebAPIService _apiService;

  YogaLearnersRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<YogaLearnersListResponse> getLearners({
    required String tab,
    String? search,
    Function(AppError error)? onError,
    Function(YogaLearnersListResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    final query = <String, dynamic>{'tab': tab};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    return _apiService.executeAPI<YogaLearnersListResponse>(
      methodToCall: _apiService.dio.get(
        urlYogaLearners,
        queryParameters: query,
      ),
      converter: (data) => YogaLearnersListResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLearnerDetailModel> getLearnerDetail({
    required int id,
    Function(AppError error)? onError,
    Function(YogaLearnerDetailModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaLearnerDetailModel>(
      methodToCall: _apiService.dio.get(urlYogaLearnerDetail(id)),
      converter: (data) => YogaLearnerDetailModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLearnerProgrammeResponse> getLearnerProgramme({
    required int learnerId,
    Function(AppError error)? onError,
    Function(YogaLearnerProgrammeResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaLearnerProgrammeResponse>(
      methodToCall: _apiService.dio.get(urlYogaLearnerProgramme(learnerId)),
      converter: (data) => YogaLearnerProgrammeResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaLearnerDetailModel> assignLearnerProgramme({
    required int learnerId,
    required String name,
    required String level,
    required String startDate,
    int durationDays = 7,
    int? yogaPracticeId,
    int? meditationPracticeId,
    int? breathingPracticeId,
    required String reminderTime,
    Function(AppError error)? onError,
    Function(YogaLearnerDetailModel response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();

    final body = <String, dynamic>{
      'name': name,
      'level': level,
      'start_date': startDate,
      'duration_days': durationDays,
      if (yogaPracticeId != null) 'yoga_practice_id': yogaPracticeId,
      if (meditationPracticeId != null)
        'meditation_practice_id': meditationPracticeId,
      if (breathingPracticeId != null)
        'breathing_practice_id': breathingPracticeId,
      'reminder_time': reminderTime,
    };

    return _apiService.executeAPI<YogaLearnerDetailModel>(
      methodToCall: _apiService.dio.post(
        urlYogaLearnerProgramme(learnerId),
        data: body,
      ),
      converter: (data) => YogaLearnerDetailModel.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }

  Future<YogaPracticesListResponse> getPractices({
    required String category,
    String query = '',
    Function(AppError error)? onError,
    Function(YogaPracticesListResponse response)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<YogaPracticesListResponse>(
      methodToCall: _apiService.dio.get(
        urlYogaPractices,
        queryParameters: {
          'category': category,
          'q': query.trim(),
        },
      ),
      converter: (data) => YogaPracticesListResponse.fromJson(data),
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
