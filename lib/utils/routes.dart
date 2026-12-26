import 'package:zemyora_doctor/features/register/view/international_credentials_screen.dart';
import 'package:zemyora_doctor/features/register/view/medical_registration_screen.dart';
import 'package:zemyora_doctor/features/register/view/personal_details_screen.dart';
import 'package:zemyora_doctor/features/register/view/professional_details_screen.dart';
import 'package:zemyora_doctor/features/register/view/profile_created_screen.dart';
import 'package:zemyora_doctor/features/register/view/upload_documents_screen.dart';
import 'package:zemyora_doctor/features/schedule/view/daily_schedule_screen.dart';
import 'package:zemyora_doctor/features/appointments/view/appointment_details_screen.dart';
import 'package:zemyora_doctor/features/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/features/booking_requests/view/booking_request_details_screen.dart';
import 'package:zemyora_doctor/features/booking_requests/view/booking_requests_screen.dart';
import 'package:zemyora_doctor/features/consultation/view/audio_consultation_screen.dart';
import 'package:zemyora_doctor/features/consultation/view/consultation_notes_screen.dart';
import 'package:zemyora_doctor/features/consultation/view/video_consultation_screen.dart';
import 'package:zemyora_doctor/features/consultation/view/waiting_room_screen.dart';
import 'package:zemyora_doctor/features/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/features/notifications/view/notifications_screen.dart';
import 'package:zemyora_doctor/features/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora_doctor/features/patients/view/consultation_history_screen.dart';
import 'package:zemyora_doctor/features/patients/view/medical_history_screen.dart';
import 'package:zemyora_doctor/features/patients/view/medical_reports_screen.dart';
import 'package:zemyora_doctor/features/patients/view/patient_profile_screen.dart';
import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/features/profile/view/active_sessions_screen.dart';
import 'package:zemyora_doctor/features/profile/view/consultation_settings_screen.dart';
import 'package:zemyora_doctor/features/profile/view/earnings_payments_screen.dart';
import 'package:zemyora_doctor/features/profile/view/edit_profile_screen.dart';
import 'package:zemyora_doctor/features/profile/view/medical_record_permissions_screen.dart';
import 'package:zemyora_doctor/features/profile/view/notification_preferences_screen.dart';
import 'package:zemyora_doctor/features/profile/view/privacy_security_screen.dart';
import 'package:zemyora_doctor/features/profile/view/professional_credentials_screen.dart';
import 'package:zemyora_doctor/features/splashscreen/view/splashscreen.dart';
import 'package:zemyora_doctor/features/support/view/contact_support_screen.dart';
import 'package:zemyora_doctor/features/support/view/help_support_screen.dart';
import 'package:zemyora_doctor/utils/connection_failed_screen.dart';
import 'package:flutter/material.dart';

Map<String, Widget Function(BuildContext context)> appRoutes() => {
      SplashScreen.routeName: (context) => const SplashScreen(),
      OtpLoginScreen.routeName: (context) => const OtpLoginScreen(),
      CreateProfileProfessionalDetailsScreen.routeName: (context) =>
          const CreateProfileProfessionalDetailsScreen(),
      MedicalRegistrationScreen.routeName: (context) =>
          const MedicalRegistrationScreen(),
      InternationalCredentialsScreen.routeName: (context) =>
          const InternationalCredentialsScreen(),
      ProfileCreatedScreen.routeName: (context) => const ProfileCreatedScreen(),
      CreateProfileUploadDocumentsScreen.routeName: (context) =>
          const CreateProfileUploadDocumentsScreen(),
      MainPageScreen.routeName: (context) => const MainPageScreen(),
      NotificationsScreen.routeName: (context) => const NotificationsScreen(),
      BookingRequestsScreen.routeName: (context) =>
          const BookingRequestsScreen(),
      DailyScheduleScreen.routeName: (context) => const DailyScheduleScreen(),
      EditProfileScreen.routeName: (context) => const EditProfileScreen(),
      EarningsPaymentsScreen.routeName: (context) =>
          const EarningsPaymentsScreen(),
      HelpSupportScreen.routeName: (context) => const HelpSupportScreen(),
      ContactSupportScreen.routeName: (context) => const ContactSupportScreen(),
      PrivacySecurityScreen.routeName: (context) =>
          const PrivacySecurityScreen(),
      ProfessionalCredentialsScreen.routeName: (context) =>
          const ProfessionalCredentialsScreen(),
      ConsultationSettingsScreen.routeName: (context) =>
          const ConsultationSettingsScreen(),
      NotificationPreferencesScreen.routeName: (context) =>
          const NotificationPreferencesScreen(),
      ActiveSessionsScreen.routeName: (context) => const ActiveSessionsScreen(),
      MedicalRecordPermissionsScreen.routeName: (context) =>
          const MedicalRecordPermissionsScreen(),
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
    case PatientProfileScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return PatientProfileScreen(patient: patient);
    case MedicalHistoryScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return MedicalHistoryScreen(patient: patient);
    case MedicalReportsScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return MedicalReportsScreen(patient: patient);
    case ConsultationHistoryScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return ConsultationHistoryScreen(patient: patient);
    case AppointmentDetailsScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return AppointmentDetailsScreen(appointment: appointment);
    case WaitingRoomScreen.routeName:
      final params = settings.arguments as WaitingRoomParams;
      return WaitingRoomScreen(params: params);
    case VideoConsultationScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return VideoConsultationScreen(patient: patient);
    case AudioConsultationScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return AudioConsultationScreen(patient: patient);
    case ConsultationNotesScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return ConsultationNotesScreen(patient: patient);
    case BookingRequestDetailsScreen.routeName:
      final request = settings.arguments as BookingRequestModel;
      return BookingRequestDetailsScreen(request: request);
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
