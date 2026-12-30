import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemyora_doctor/features/doctor/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/wellness/main_page/view/wellness_main_page_screen.dart';
import 'package:zemyora_doctor/features/yoga/main_page/view/yoga_main_page_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/sp_keys.dart' as sp_keys;

class SplashViewModel extends ViewModel {
  String _resolveHomeRoute(SharedPreferences sp) {
    final role = (sp.getString(sp_keys.keyRole) ?? '').toUpperCase();
    if (role.contains('WELLNESS')) return WellnessMainPageScreen.routeName;
    if (role.contains('YOGA')) return YogaMainPageScreen.routeName;
    return MainPageScreen.routeName;
  }

  Future<void> checkSession(BuildContext context) async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString(sp_keys.keyToken);
    if (token != null && token.trim().isNotEmpty) {
      await WebAPIService().initTokenToHeader();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        _resolveHomeRoute(sp),
        (route) => false,
      );
    }
  }

  Future<void> onGetStarted(BuildContext context) async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString(sp_keys.keyToken);
    if (!context.mounted) return;
    if (token != null && token.trim().isNotEmpty) {
      await WebAPIService().initTokenToHeader();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        _resolveHomeRoute(sp),
        (route) => false,
      );
    } else {
      Navigator.pushNamed(context, OtpLoginScreen.routeName);
    }
  }
}
