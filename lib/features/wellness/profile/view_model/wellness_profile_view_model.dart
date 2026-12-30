import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/wellness/profile/model/wellness_profile_model.dart';
import 'package:zemyora_doctor/features/wellness/profile/repository/wellness_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/utils/sp_keys.dart' as sp_keys;

class WellnessProfileViewModel extends ViewModel {
  final WellnessProfileRepository _repository;

  WellnessProfileModel? _profile;
  bool _isSigningOut = false;

  WellnessProfileViewModel({WellnessProfileRepository? repository})
      : _repository = repository ?? WellnessProfileRepository();

  WellnessProfileModel? get profile => _profile;
  bool get isSigningOut => _isSigningOut;

  String get coachName =>
      (_profile?.fullName.isNotEmpty == true) ? _profile!.fullName : 'Coach';

  String? get profilePhotoUrl => _profile?.profilePhotoUrl;

  String get subtitleMeta {
    final role = (_profile?.roleLabel.isNotEmpty == true)
        ? _profile!.roleLabel
        : 'Wellness coach';
    final years = _profile?.yearsOfExperience ?? 0;
    if (years > 0) {
      return '$role • $years ${years == 1 ? 'year' : 'years'}';
    }
    return role;
  }

  Future<void> fetchProfile({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getProfile(
        onSuccess: (response) {
          _profile = response;
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load profile.',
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

  Future<void> signOut(BuildContext context) async {
    if (_isSigningOut) return;

    _isSigningOut = true;
    notifyListeners();

    String toastMessage = 'Signed out successfully.';
    try {
      await _repository.signOut(
        onSuccess: (response) {
          final apiMsg = response['message']?.toString().trim();
          if (apiMsg != null && apiMsg.isNotEmpty) {
            toastMessage = apiMsg;
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Proceed with local sign-out
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(sp_keys.keyToken);
      await prefs.remove(sp_keys.keyRole);
      _isSigningOut = false;
      notifyListeners();
    }

    if (!context.mounted) return;
    showToast(toastMessage);
    Navigator.pushNamedAndRemoveUntil(
      context,
      OtpLoginScreen.routeName,
      (route) => false,
    );
  }
}
