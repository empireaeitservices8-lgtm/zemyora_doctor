import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/model/yoga_personal_details_model.dart';
import 'package:zemyora_doctor/features/yoga/profile/repository/yoga_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/utils/sp_keys.dart' as sp_keys;

class YogaProfileViewModel extends ViewModel {
  final YogaProfileRepository _repository;

  YogaPersonalDetailsModel? _profile;
  bool _hasLoadedOnce = false;
  bool _isSigningOut = false;

  YogaProfileViewModel({YogaProfileRepository? repository})
      : _repository = repository ?? YogaProfileRepository();

  YogaPersonalDetailsModel? get profile => _profile;
  bool get hasLoadedOnce => _hasLoadedOnce;
  bool get isSigningOut => _isSigningOut;

  String get instructorName =>
      _profile?.fullName.isNotEmpty == true ? _profile!.fullName : 'Instructor';

  String get subtitleMeta {
    final loc = _profile?.locationSummary ?? '';
    if (loc.isNotEmpty) return 'Yoga instructor • $loc';
    return 'Yoga instructor';
  }

  String? get profilePhotoUrl => _profile?.profilePhotoUrl;

  Future<void> fetchProfile({bool showLoader = true}) async {
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getPersonalDetails(
        onSuccess: (response) {
          _profile = response;
          _hasLoadedOnce = true;
        },
        onError: (error) {
          _hasLoadedOnce = true;
        },
      );
    } catch (_) {
      _hasLoadedOnce = true;
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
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
        onError: (_) {
          // Proceed with local sign-out even if token was already invalidated
        },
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
