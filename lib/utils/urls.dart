import 'package:zemyora_doctor/helpers/url_helpers.dart';

String urlBase = UrlHelpers.baseURL;

// Auth
String urlSendOtp = '$urlBase/doctor/auth/otp/send/';
String urlVerifyOtp = '$urlBase/doctor/auth/otp/verify/';
String urlDoctorLogout = '$urlBase/doctor/auth/logout/';

// Profile Registration
String urlProfileStep1 = '$urlBase/doctor/profile/step1/';
String urlProfileStep2Options = '$urlBase/doctor/profile/step2/options/';
String urlProfileStep2 = '$urlBase/doctor/profile/step2/';
String urlProfileStep3Options = '$urlBase/doctor/profile/step3/options/';
String urlProfileStep3 = '$urlBase/doctor/profile/step3/';
String urlProfileStep4Options = '$urlBase/doctor/profile/step4/options/';
String urlProfileStep4 = '$urlBase/doctor/profile/step4/';

// Doctor Practice Setup
String urlDoctorProfile = '$urlBase/doctor/profile/';
String urlDoctorProfileEdit = '$urlBase/doctor/profile/edit/';
String urlDoctorCredentials = '$urlBase/doctor/credentials/';
String urlDoctorCredentialsOptions = '$urlBase/doctor/credentials/options/';
String urlDoctorEarnings = '$urlBase/doctor/earnings/';
String urlDoctorFees = '$urlBase/doctor/fees/';
String urlDoctorAvailability = '$urlBase/doctor/availability/';
String urlDoctorConsultationSettings = '$urlBase/doctor/consultation-settings/';
String urlDoctorNotificationPreferences =
    '$urlBase/doctor/notifications/preferences/';
String urlDoctorNotifications = '$urlBase/doctor/notifications/';
String urlDoctorNotificationRead(int id) =>
    '$urlBase/doctor/notifications/$id/read/';

// Doctor Dashboard
String urlDoctorHome = '$urlBase/doctor/home/';
String urlDoctorInstantCalls = '$urlBase/doctor/instant-calls/';
String urlDoctorSchedule = '$urlBase/doctor/schedule/';
String urlDoctorAppointmentDetail(int id) =>
    '$urlBase/doctor/appointments/$id/';
String urlDoctorAppointmentStart(int id) =>
    '$urlBase/doctor/appointments/$id/start/';
String urlDoctorAppointmentWaitingRoom(int id) =>
    '$urlBase/doctor/appointments/$id/waiting-room/';
String urlDoctorAppointmentEnd(int id) =>
    '$urlBase/doctor/appointments/$id/end/';
String urlDoctorAppointmentNotes(int id) =>
    '$urlBase/doctor/appointments/$id/notes/';
String urlDoctorPrescriptionOptions = '$urlBase/doctor/prescriptions/options/';
String urlDoctorPatients = '$urlBase/doctor/patients/';
String urlDoctorPatientDetail(int id) => '$urlBase/doctor/patients/$id/';
String urlDoctorPatientMedicalHistory(int patientId) =>
    '$urlBase/doctor/patients/$patientId/medical-history/';
String urlDoctorPatientReports(int patientId) =>
    '$urlBase/doctor/patients/$patientId/reports/';
String urlDoctorPatientConsultations(int patientId) =>
    '$urlBase/doctor/patients/$patientId/consultations/';
String urlDoctorPatientPrescriptions(int patientId) =>
    '$urlBase/doctor/patients/$patientId/prescriptions/';

// Support
String urlDoctorSupport = '$urlBase/doctor/support/';

// Yoga Registration
String urlYogaProfileStep1 = '$urlBase/yoga/profile/step1/';
String urlYogaProfileStep2Options = '$urlBase/yoga/profile/step2/options/';
String urlYogaProfileStep2 = '$urlBase/yoga/profile/step2/';
String urlYogaProfileStep3 = '$urlBase/yoga/profile/step3/';
String urlYogaProfileStep4Options = '$urlBase/yoga/profile/step4/options/';
String urlYogaProfileStep4 = '$urlBase/yoga/profile/step4/';
String urlYogaFees = '$urlBase/yoga/fees/';
String urlYogaAvailability = '$urlBase/yoga/availability/';
String urlYogaHome = '$urlBase/yoga/home/';
String urlYogaSessions = '$urlBase/yoga/sessions/';
String urlYogaSessionDetail(int id) => '$urlBase/yoga/sessions/$id/';
String urlYogaSessionParticipants(int id) =>
    '$urlBase/yoga/sessions/$id/participants/';
String urlYogaSessionLobby(int id) => '$urlBase/yoga/sessions/$id/lobby/';
String urlYogaSessionStart(int id) => '$urlBase/yoga/sessions/$id/start/';
String urlYogaSessionRecording(int id) =>
    '$urlBase/yoga/sessions/$id/recording/';
String urlYogaSessionRecordingConfirm(int id) =>
    '$urlBase/yoga/sessions/$id/recording/confirm/';
String urlYogaSessionEnd(int id) => '$urlBase/yoga/sessions/$id/end/';
String urlYogaLibrary = '$urlBase/yoga/library/';
String urlYogaLibraryDetail(int id) => '$urlBase/yoga/library/$id/';
String urlYogaLibrarySubmit(int id) => '$urlBase/yoga/library/$id/submit/';
String urlYogaLearners = '$urlBase/yoga/learners/';
String urlYogaLearnerDetail(int id) => '$urlBase/yoga/learners/$id/';
String urlYogaLearnerProgramme(int id) =>
    '$urlBase/yoga/learners/$id/programme/';
String urlYogaPractices = '$urlBase/yoga/practices/';
String urlYogaCredentials = '$urlBase/yoga/credentials/';
String urlYogaTeachingSettings = '$urlBase/yoga/teaching-settings/';
String urlYogaPreferences = '$urlBase/yoga/preferences/';
String urlYogaSupport = '$urlBase/yoga/support/';

// Wellness Registration
String urlWellnessProfileStep2Options =
    '$urlBase/wellness/profile/step2/options/';
String urlWellnessProfileStep2 = '$urlBase/wellness/profile/step2/';
String urlWellnessProfileStep3 = '$urlBase/wellness/profile/step3/';
String urlWellnessSetup = '$urlBase/wellness/setup/';
String urlWellnessHome = '$urlBase/wellness/home/';
String urlWellnessNotifications = '$urlBase/wellness/notifications/';
String urlWellnessPlanRequests = '$urlBase/wellness/plan-requests/';
String urlWellnessCheckinReview(int id) =>
    '$urlBase/wellness/checkins/$id/review/';
String urlWellnessSchedule = '$urlBase/wellness/schedule/';
String urlWellnessClients = '$urlBase/wellness/clients/';
String urlWellnessClientDetail(int id) => '$urlBase/wellness/clients/$id/';
String urlWellnessClientLastSession(int id) =>
    '$urlBase/wellness/clients/$id/last-session/';
String urlWellnessClientPlan(int id) => '$urlBase/wellness/clients/$id/plan/';
String urlWellnessProfile = '$urlBase/wellness/profile/';
String urlWellnessSupport = '$urlBase/wellness/support/';
