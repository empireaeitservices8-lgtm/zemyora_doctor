import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/consultation_settings_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/doctor_profile_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/repository/profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/utils/sp_keys.dart' as sp_keys;

class ProfileViewModel extends ViewModel {
  final ProfileRepository _repository;

  DoctorProfileModel? _profile;
  ConsultationSettingsModel? _consultationSettings;
  String? _errorMessage;

  ProfileViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  DoctorProfileModel? get profile => _profile;
  ConsultationSettingsModel? get consultationSettings => _consultationSettings;
  String? get errorMessage => _errorMessage;

  String get consultationSettingsSubtitle {
    final s = _consultationSettings;
    if (s == null) return 'Fees, availability & consultation modes';
    final parts = <String>[];
    if (s.videoFee > 0 || s.audioFee > 0) {
      parts.add('Video: ₹${s.videoFee} • Audio: ₹${s.audioFee}');
    }
    if (s.startTime.isNotEmpty && s.endTime.isNotEmpty) {
      parts.add('${s.startTime}–${s.endTime}');
    }
    return parts.isNotEmpty
        ? parts.join(' • ')
        : 'Fees, availability & consultation modes';
  }

  String get doctorName {
    final name = _profile?.fullName.trim() ?? '';
    return name.isNotEmpty ? name : 'Doctor';
  }

  String get specialization => _profile?.specialization ?? '';

  String get credentialsSummary {
    final qual = _profile?.qualifications.trim() ?? '';
    final years = _profile?.experienceYears ?? 0;
    final parts = <String>[];
    if (qual.isNotEmpty) parts.add(qual);
    if (years > 0) parts.add('$years years');
    return parts.join(' • ');
  }

  String? get profilePhotoUrl {
    final url = _profile?.profilePhotoUrl?.trim();
    if (url == null || url.isEmpty) return null;
    return url;
  }

  Future<void> fetchProfile() async {
    if (isLoading) return;
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        _repository.getDoctorProfile(
          onSuccess: (data) {
            _profile = data;
          },
          onError: (error) {
            _errorMessage = error.message.isNotEmpty
                ? error.message
                : 'Failed to load profile.';
          },
        ),
        _repository.getConsultationSettings(
          onSuccess: (settings) {
            _consultationSettings = settings;
          },
          onError: (_) {
            // Keep default subtitle if settings fetch fails
          },
        ),
      ]);
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut(BuildContext context) async {
    String? toastMsg;
    try {
      await _repository.logout(
        onSuccess: (message) {
          toastMsg = message;
        },
        onError: (_) {
          // Proceed with local sign-out even if server logout fails
        },
      );
    } catch (_) {
      // Handled in onError callback
    }

    final sp = await SharedPreferences.getInstance();
    await sp.remove(sp_keys.keyToken);
    await sp.remove(sp_keys.keyRole);

    showToast(
      (toastMsg != null && toastMsg!.isNotEmpty)
          ? toastMsg!
          : 'Signed out successfully.',
    );

    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      OtpLoginScreen.routeName,
      (route) => false,
    );
  }
}
