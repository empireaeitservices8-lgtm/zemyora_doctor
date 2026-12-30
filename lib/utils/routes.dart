import 'package:zemyora_doctor/features/doctor/register/view/international_credentials_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/medical_registration_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/personal_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/professional_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/profile_created_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/upload_documents_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view/verification_pending_screen.dart';
import 'package:zemyora_doctor/features/doctor/schedule/view/daily_schedule_screen.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view/appointment_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/view/booking_request_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/view/booking_requests_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/audio_consultation_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/consultation_notes_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/video_consultation_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/waiting_room_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view_model/consultation_call_view_model.dart';
import 'package:zemyora_doctor/features/doctor/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/features/doctor/notifications/view/notification_category_screen.dart';
import 'package:zemyora_doctor/features/doctor/notifications/view/notifications_screen.dart';
import 'package:zemyora_doctor/features/doctor/otp_login/view/otp_login_screen.dart';
import 'package:zemyora_doctor/features/doctor/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/consultation_history_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/medical_history_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/medical_reports_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/patient_profile_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/active_sessions_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/consultation_settings_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/earnings_payments_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/edit_profile_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/medical_record_permissions_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/notification_preferences_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/privacy_security_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/professional_credentials_screen.dart';
import 'package:zemyora_doctor/features/doctor/splashscreen/view/splashscreen.dart';
import 'package:zemyora_doctor/features/doctor/support/view/contact_support_screen.dart';
import 'package:zemyora_doctor/features/doctor/support/view/help_support_screen.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_client_details_screen.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_last_coaching_session_screen.dart';
import 'package:zemyora_doctor/features/wellness/clients/view_model/wellness_client_details_view_model.dart';
import 'package:zemyora_doctor/features/wellness/main_page/view/wellness_main_page_screen.dart';
import 'package:zemyora_doctor/features/wellness/notifications/view/wellness_notifications_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_assigned_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_edit_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_plan_requests_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/features/wellness/profile/view/wellness_coaching_setup_screen.dart';
import 'package:zemyora_doctor/features/wellness/profile/view/wellness_help_support_screen.dart';
import 'package:zemyora_doctor/features/wellness/progress/view/wellness_review_progress_screen.dart';
import 'package:zemyora_doctor/features/wellness/progress/view_model/wellness_review_progress_view_model.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_coaching_credentials_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_coaching_details_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_personal_details_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_profile_created_screen.dart';
import 'package:zemyora_doctor/features/yoga/learners/view/yoga_learner_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/learners/view/yoga_personalised_programme_screen.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_learner_details_view_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_personalised_programme_view_model.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_content_review_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_upload_content_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view_model/yoga_content_review_view_model.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view/yoga_class_lobby_screen.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view/yoga_live_class_screen.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view_model/yoga_class_lobby_view_model.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view_model/yoga_live_class_view_model.dart';
import 'package:zemyora_doctor/features/yoga/main_page/view/yoga_main_page_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_account_settings_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_help_support_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_profile_credentials_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_teaching_settings_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_personal_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_professional_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_profile_created_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_teaching_credentials_screen.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_teaching_preferences_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/create_yoga_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_completed_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_participants_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_session_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_completed_session_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_participants_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_session_details_view_model.dart';
import 'package:zemyora_doctor/utils/connection_failed_screen.dart';
import 'package:flutter/material.dart';

Map<String, Widget Function(BuildContext context)> appRoutes() => {
      SplashScreen.routeName: (context) => const SplashScreen(),
      OtpLoginScreen.routeName: (context) => const OtpLoginScreen(),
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
      YogaMainPageScreen.routeName: (context) => const YogaMainPageScreen(),
      YogaTeachingSettingsScreen.routeName: (context) =>
          const YogaTeachingSettingsScreen(),
      YogaAccountSettingsScreen.routeName: (context) =>
          const YogaAccountSettingsScreen(),
      YogaHelpSupportScreen.routeName: (context) =>
          const YogaHelpSupportScreen(),
      YogaProfileCredentialsScreen.routeName: (context) =>
          const YogaProfileCredentialsScreen(),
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
    case CreateProfileProfessionalDetailsScreen.routeName:
      final params = settings.arguments is CreateProfileProfessionalDetailsParams
          ? settings.arguments as CreateProfileProfessionalDetailsParams
          : const CreateProfileProfessionalDetailsParams();
      return CreateProfileProfessionalDetailsScreen(params: params);
    case MedicalRegistrationScreen.routeName:
      final params = settings.arguments is MedicalRegistrationParams
          ? settings.arguments as MedicalRegistrationParams
          : const MedicalRegistrationParams();
      return MedicalRegistrationScreen(params: params);
    case InternationalCredentialsScreen.routeName:
      final params = settings.arguments is InternationalCredentialsParams
          ? settings.arguments as InternationalCredentialsParams
          : const InternationalCredentialsParams();
      return InternationalCredentialsScreen(params: params);
    case ProfileCreatedScreen.routeName:
      final params = settings.arguments is ProfileCreatedParams
          ? settings.arguments as ProfileCreatedParams
          : const ProfileCreatedParams();
      return ProfileCreatedScreen(params: params);
    case VerificationPendingScreen.routeName:
      final params = settings.arguments is VerificationPendingParams
          ? settings.arguments as VerificationPendingParams
          : const VerificationPendingParams();
      return VerificationPendingScreen(params: params);
    case YogaPersonalDetailsScreen.routeName:
      final params = settings.arguments is YogaPersonalDetailsParams
          ? settings.arguments as YogaPersonalDetailsParams
          : const YogaPersonalDetailsParams();
      return YogaPersonalDetailsScreen(params: params);
    case YogaProfessionalDetailsScreen.routeName:
      final params = settings.arguments is YogaProfessionalDetailsParams
          ? settings.arguments as YogaProfessionalDetailsParams
          : const YogaProfessionalDetailsParams();
      return YogaProfessionalDetailsScreen(params: params);
    case YogaTeachingCredentialsScreen.routeName:
      final params = settings.arguments is YogaTeachingCredentialsParams
          ? settings.arguments as YogaTeachingCredentialsParams
          : const YogaTeachingCredentialsParams();
      return YogaTeachingCredentialsScreen(params: params);
    case YogaTeachingPreferencesScreen.routeName:
      final params = settings.arguments is YogaTeachingPreferencesParams
          ? settings.arguments as YogaTeachingPreferencesParams
          : const YogaTeachingPreferencesParams();
      return YogaTeachingPreferencesScreen(params: params);
    case YogaProfileCreatedScreen.routeName:
      final params = settings.arguments is YogaProfileCreatedParams
          ? settings.arguments as YogaProfileCreatedParams
          : const YogaProfileCreatedParams();
      return YogaProfileCreatedScreen(params: params);
    case CreateYogaSessionScreen.routeName:
      final params = settings.arguments is CreateYogaSessionParams
          ? settings.arguments as CreateYogaSessionParams
          : const CreateYogaSessionParams();
      return CreateYogaSessionScreen(params: params);
    case YogaSessionDetailsScreen.routeName:
      final params = settings.arguments is YogaSessionDetailsParams
          ? settings.arguments as YogaSessionDetailsParams
          : const YogaSessionDetailsParams();
      return YogaSessionDetailsScreen(params: params);
    case YogaParticipantsScreen.routeName:
      final params = settings.arguments is YogaParticipantsParams
          ? settings.arguments as YogaParticipantsParams
          : const YogaParticipantsParams();
      return YogaParticipantsScreen(params: params);
    case YogaCompletedSessionScreen.routeName:
      final params = settings.arguments is YogaCompletedSessionParams
          ? settings.arguments as YogaCompletedSessionParams
          : const YogaCompletedSessionParams();
      return YogaCompletedSessionScreen(params: params);
    case YogaClassLobbyScreen.routeName:
      final params = settings.arguments is YogaClassLobbyParams
          ? settings.arguments as YogaClassLobbyParams
          : const YogaClassLobbyParams();
      return YogaClassLobbyScreen(params: params);
    case YogaLiveClassScreen.routeName:
      final params = settings.arguments is YogaLiveClassParams
          ? settings.arguments as YogaLiveClassParams
          : const YogaLiveClassParams();
      return YogaLiveClassScreen(params: params);
    case YogaUploadContentScreen.routeName:
      final params = settings.arguments is YogaUploadContentParams
          ? settings.arguments as YogaUploadContentParams
          : const YogaUploadContentParams();
      return YogaUploadContentScreen(params: params);
    case YogaContentReviewScreen.routeName:
      final params = settings.arguments is YogaContentReviewParams
          ? settings.arguments as YogaContentReviewParams
          : const YogaContentReviewParams();
      return YogaContentReviewScreen(params: params);
    case YogaLearnerDetailsScreen.routeName:
      final params = settings.arguments is YogaLearnerDetailsParams
          ? settings.arguments as YogaLearnerDetailsParams
          : const YogaLearnerDetailsParams();
      return YogaLearnerDetailsScreen(params: params);
    case YogaPersonalisedProgrammeScreen.routeName:
      final params = settings.arguments is YogaPersonalisedProgrammeParams
          ? settings.arguments as YogaPersonalisedProgrammeParams
          : const YogaPersonalisedProgrammeParams();
      return YogaPersonalisedProgrammeScreen(params: params);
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
      if (settings.arguments is ConsultationCallParams) {
        final params = settings.arguments as ConsultationCallParams;
        return VideoConsultationScreen(
          patient: params.patient,
          appointmentId: params.appointmentId,
          session: params.session,
        );
      }
      final patient = settings.arguments as PatientItem;
      return VideoConsultationScreen(patient: patient);
    case AudioConsultationScreen.routeName:
      if (settings.arguments is ConsultationCallParams) {
        final params = settings.arguments as ConsultationCallParams;
        return AudioConsultationScreen(
          patient: params.patient,
          appointmentId: params.appointmentId,
          session: params.session,
        );
      }
      final patient = settings.arguments as PatientItem;
      return AudioConsultationScreen(patient: patient);
    case ConsultationNotesScreen.routeName:
      final patient = settings.arguments as PatientItem;
      return ConsultationNotesScreen(patient: patient);
    case BookingRequestDetailsScreen.routeName:
      final request = settings.arguments as BookingRequestModel;
      return BookingRequestDetailsScreen(request: request);
    case NotificationCategoryScreen.routeName:
      final params = settings.arguments as NotificationCategoryParams;
      return NotificationCategoryScreen(params: params);
    case WellnessPersonalDetailsScreen.routeName:
      final params = settings.arguments is WellnessPersonalDetailsParams
          ? settings.arguments as WellnessPersonalDetailsParams
          : const WellnessPersonalDetailsParams();
      return WellnessPersonalDetailsScreen(params: params);
    case WellnessCoachingDetailsScreen.routeName:
      final params = settings.arguments is WellnessCoachingDetailsParams
          ? settings.arguments as WellnessCoachingDetailsParams
          : const WellnessCoachingDetailsParams();
      return WellnessCoachingDetailsScreen(params: params);
    case WellnessCoachingCredentialsScreen.routeName:
      final params = settings.arguments is WellnessCoachingCredentialsParams
          ? settings.arguments as WellnessCoachingCredentialsParams
          : const WellnessCoachingCredentialsParams();
      return WellnessCoachingCredentialsScreen(params: params);
    case WellnessProfileCreatedScreen.routeName:
      final params = settings.arguments is WellnessProfileCreatedParams
          ? settings.arguments as WellnessProfileCreatedParams
          : const WellnessProfileCreatedParams();
      return WellnessProfileCreatedScreen(params: params);
    case WellnessMainPageScreen.routeName:
      return const WellnessMainPageScreen();
    case WellnessNotificationsScreen.routeName:
      return const WellnessNotificationsScreen();
    case WellnessPlanRequestsScreen.routeName:
      return const WellnessPlanRequestsScreen();
    case WellnessReviewProgressScreen.routeName:
      final params = settings.arguments is WellnessReviewProgressParams
          ? settings.arguments as WellnessReviewProgressParams
          : const WellnessReviewProgressParams();
      return WellnessReviewProgressScreen(params: params);
    case WellnessHelpSupportScreen.routeName:
      return const WellnessHelpSupportScreen();
    case WellnessCoachingSetupScreen.routeName:
      final params = settings.arguments is WellnessCoachingSetupParams
          ? settings.arguments as WellnessCoachingSetupParams
          : const WellnessCoachingSetupParams();
      return WellnessCoachingSetupScreen(params: params);
    case WellnessClientDetailsScreen.routeName:
      final params = settings.arguments is WellnessClientDetailsParams
          ? settings.arguments as WellnessClientDetailsParams
          : const WellnessClientDetailsParams();
      return WellnessClientDetailsScreen(params: params);
    case WellnessLastCoachingSessionScreen.routeName:
      final params = settings.arguments is WellnessLastCoachingSessionParams
          ? settings.arguments as WellnessLastCoachingSessionParams
          : const WellnessLastCoachingSessionParams();
      return WellnessLastCoachingSessionScreen(params: params);
    case WellnessAssignedPlanScreen.routeName:
      final params = settings.arguments is WellnessPlanParams
          ? settings.arguments as WellnessPlanParams
          : const WellnessPlanParams();
      return WellnessAssignedPlanScreen(params: params);
    case WellnessEditPlanScreen.routeName:
      final params = settings.arguments is WellnessPlanParams
          ? settings.arguments as WellnessPlanParams
          : const WellnessPlanParams();
      return WellnessEditPlanScreen(params: params);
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
