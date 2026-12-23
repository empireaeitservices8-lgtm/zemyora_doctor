import 'package:zemyora_doctor/features/create_profile_personal_details/view/create_profile_personal_details_screen.dart';
import 'package:zemyora_doctor/features/create_profile_professional_details/view/create_profile_professional_details_screen.dart';
import 'package:zemyora_doctor/features/create_profile_upload_documents/view/create_profile_upload_documents_screen.dart';
import 'package:zemyora_doctor/features/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora_doctor/features/splashscreen/view/splashscreen.dart';
import 'package:zemyora_doctor/utils/connection_failed_screen.dart';
import 'package:flutter/material.dart';

Map<String, Widget Function(BuildContext context)> appRoutes() => {
      SplashScreen.routeName: (context) => const SplashScreen(),
      OtpLoginScreen.routeName: (context) => const OtpLoginScreen(),
      CreateProfileProfessionalDetailsScreen.routeName: (context) =>
          const CreateProfileProfessionalDetailsScreen(),
      CreateProfileUploadDocumentsScreen.routeName: (context) =>
          const CreateProfileUploadDocumentsScreen(),
    };

Widget? _getScreen(RouteSettings settings) {
  switch (settings.name) {
    case OtpVerificationScreen.routeName:
      final params = settings.arguments is OtpVerificationParams
          ? settings.arguments as OtpVerificationParams
          : const OtpVerificationParams();
      return OtpVerificationScreen(params: params);
    case CreateProfilePersonalDetailsScreen.routeName:
      final params = settings.arguments is CreateProfilePersonalDetailsParams
          ? settings.arguments as CreateProfilePersonalDetailsParams
          : const CreateProfilePersonalDetailsParams();
      return CreateProfilePersonalDetailsScreen(params: params);
    case ConnectionFailedScreen.routeName:
      ConnectionFailedScreenParams params =
          settings.arguments as ConnectionFailedScreenParams;
      return ConnectionFailedScreen(
        param: params,
      );
    default:
      return null;
  }
}

RouteFactory onAppGenerateRoute() => (settings) {
      Widget? screen = _getScreen(settings);
      if (screen != null) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => screen,
          transitionsBuilder: (_, a, __, c) {
            return FadeTransition(opacity: a, child: c);
          },
        );
      }
      return null;
    };
