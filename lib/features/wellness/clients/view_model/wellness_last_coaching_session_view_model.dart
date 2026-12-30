import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/wellness/clients/model/wellness_clients_model.dart';
import 'package:zemyora_doctor/features/wellness/clients/repository/wellness_clients_repository.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_last_coaching_session_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessLastCoachingSessionViewModel extends ViewModel {
  final WellnessLastCoachingSessionParams params;
  final WellnessClientsRepository _repository;

  WellnessLastSessionDetailResponseModel? _data;

  WellnessLastCoachingSessionViewModel({
    required this.params,
    WellnessClientsRepository? repository,
  }) : _repository = repository ?? WellnessClientsRepository();

  String get clientName =>
      (_data?.clientName.isNotEmpty == true) ? _data!.clientName : params.clientName;

  String get statusCountryMeta {
    if (_data != null) {
      final country = _countryDisplay(_data!.country);
      if (_data!.statusLabel.isNotEmpty && country.isNotEmpty) {
        return '${_data!.statusLabel} • $country';
      }
      return _data!.statusLabel.isNotEmpty ? _data!.statusLabel : country;
    }
    return params.statusCountryMeta;
  }

  String get sessionDateHeader {
    if (_data != null && _data!.completedAt.isNotEmpty) {
      final dt = DateTime.tryParse(_data!.completedAt)?.toLocal();
      if (dt != null) return DateFormat('d MMMM').format(dt);
    }
    return params.sessionDateHeader;
  }

  String get sessionTitle =>
      params.sessionTitle.isNotEmpty ? params.sessionTitle : 'Completed session';

  String get sessionDateTime {
    if (_data != null && _data!.completedAt.isNotEmpty) {
      final dt = DateTime.tryParse(_data!.completedAt)?.toLocal();
      if (dt != null) return DateFormat('d MMM yyyy • hh:mm a').format(dt);
    }
    return params.sessionDateTime;
  }

  String get coachingTopic =>
      (_data?.title.isNotEmpty == true) ? _data!.title : params.coachingTopic;

  String get coachingFormat => (_data?.sessionFormat.isNotEmpty == true)
      ? _data!.sessionFormat
      : params.coachingFormat;

  String get coachingSummary => (_data?.summary.isNotEmpty == true)
      ? _data!.summary
      : params.coachingSummary;

  String get recommendedCheckIn {
    if (_data != null && _data!.recommendedCheckinDate.isNotEmpty) {
      final dt = DateTime.tryParse(_data!.recommendedCheckinDate);
      if (dt != null) return DateFormat('d MMMM yyyy').format(dt);
    }
    return params.recommendedCheckIn;
  }

  String _countryDisplay(String code) {
    switch (code.trim().toUpperCase()) {
      case 'IN':
        return 'India';
      case 'AE':
        return 'UAE';
      case 'US':
        return 'United States';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'SG':
        return 'Singapore';
      case 'AU':
        return 'Australia';
      default:
        return code;
    }
  }

  Future<void> fetchLastSession({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getLastSession(
        clientId: params.clientId,
        onSuccess: (response) {
          _data = response;
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load last coaching session.',
              isError: true,
            );
          }
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
