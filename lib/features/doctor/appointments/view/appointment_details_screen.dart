import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointment_details_view_model.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/waiting_room_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/medical_history_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/patient_profile_screen.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  static const routeName = '/AppointmentDetailsScreen';

  final AppointmentItem appointment;

  const AppointmentDetailsScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  late final AppointmentDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AppointmentDetailsViewModel(appointment: widget.appointment);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showConsultationInfoSheet(
    BuildContext context,
    AppointmentDetailsViewModel vm,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Consultation information',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Primary concern',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4F5A53),
                ),
              ),
              SizedBox(height: 6.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F1),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.concernTitle.isNotEmpty
                          ? vm.concernTitle
                          : 'No concern title provided.',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    if (vm.concernNotes.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Text(
                        vm.concernNotes,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: const Color(0xFF4F5A53),
                          height: 1.45,
                        ),
                      ),
                    ],
                    if (vm.consultationInstructions.isNotEmpty) ...[
                      SizedBox(height: 10.h),
                      Text(
                        'Instructions: ${vm.consultationInstructions}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF6B736E),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F7F1),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.85, -1.0),
                      radius: 1.05,
                      colors: [
                        Color(0xFFD5E5CB),
                        Color(0x99E6F0DF),
                        Color(0x00F7F7F1),
                      ],
                      stops: [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Consumer<AppointmentDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
                                if (viewModel.isLoading)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4.r),
                                      child: const LinearProgressIndicator(
                                        minHeight: 3,
                                        backgroundColor: Color(0xFFDCE5D8),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Color(0xFF395644),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Header row
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          top: 2.h,
                                          right: 12.w,
                                          bottom: 6.h,
                                        ),
                                        child: Icon(
                                          Icons.chevron_left_rounded,
                                          size: 26.sp,
                                          color: const Color(0xFF283C30),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Appointment details',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            viewModel.bookingSubtitle,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),

                                // Patient Summary Card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.025),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 66.w,
                                        height: 66.w,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDFECDB),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                        ),
                                        child: Icon(
                                          Icons.person_rounded,
                                          size: 36.sp,
                                          color: const Color(0xFF395644),
                                        ),
                                      ),
                                      SizedBox(width: 14.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              viewModel.patientName,
                                              style: TextStyle(
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              viewModel.patientMeta,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFF707873),
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            if (viewModel.isNewBooking)
                                              Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 12.w,
                                                      vertical: 4.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFDCE8D6),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12.r),
                                                    ),
                                                    child: Text(
                                                      'Confirmed',
                                                      style: TextStyle(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF284233),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 8.w),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 12.w,
                                                      vertical: 4.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFF8EAD3),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12.r),
                                                    ),
                                                    child: Text(
                                                      'New booking',
                                                      style: TextStyle(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF8C561B),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            else
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 12.w,
                                                      vertical: 4.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFDCE8D6),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12.r),
                                                    ),
                                                    child: Text(
                                                      viewModel.visitType,
                                                      style: TextStyle(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF284233),
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    viewModel.flagEmoji,
                                                    style: TextStyle(
                                                      fontSize: 20.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                if (viewModel.isNewBooking) ...[
                                  // Appointment booked confirmation banner
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECF2E7),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(top: 1.h),
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: 19.sp,
                                            color: const Color(0xFF284233),
                                          ),
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Appointment booked',
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                'The patient selected an available time slot.',
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF6B736E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 14.h),

                                  // Date / Time / Mode info card
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(16.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: const Color(0xFFE5EAE4),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today_outlined,
                                              size: 17.sp,
                                              color: const Color(0xFF395644),
                                            ),
                                            SizedBox(width: 10.w),
                                            Text(
                                              viewModel.formattedFullDate,
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12.h),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.access_time_rounded,
                                              size: 17.sp,
                                              color: const Color(0xFF395644),
                                            ),
                                            SizedBox(width: 10.w),
                                            Text(
                                              viewModel.formattedTimeRange,
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12.h),
                                        Row(
                                          children: [
                                            Icon(
                                              viewModel.isAudio
                                                  ? Icons.call_outlined
                                                  : Icons.videocam_outlined,
                                              size: 17.sp,
                                              color: const Color(0xFF395644),
                                            ),
                                            SizedBox(width: 10.w),
                                            Text(
                                              '${viewModel.mode} • ${viewModel.visitType}',
                                              style: TextStyle(
                                                fontSize: 12.5.sp,
                                                color: const Color(0xFF6B736E),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 14.h),

                                  // Patient medical history card
                                  _DetailsNavCard(
                                    icon: Icons.description_outlined,
                                    title: 'Patient medical history',
                                    subtitle: 'View authorised health records',
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        MedicalHistoryScreen.routeName,
                                        arguments: viewModel.toPatientItem(),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 12.h),

                                  // Consultation information card
                                  _DetailsNavCard(
                                    icon: Icons.people_outline_rounded,
                                    title: 'Consultation information',
                                    subtitle: viewModel.concernTitle.isNotEmpty
                                        ? viewModel.concernTitle
                                        : 'View reason for visit',
                                    onTap: () => _showConsultationInfoSheet(
                                      context,
                                      viewModel,
                                    ),
                                  ),
                                ] else ...[
                                  // Scheduled Call Banner
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECF2E7),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 19.sp,
                                          color: const Color(0xFF283C30),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                viewModel.scheduledTitle,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                viewModel.scheduleRange,
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color:
                                                      const Color(0xFF6B736E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 14.h),

                                  // Medical history card
                                  _DetailsNavCard(
                                    icon: Icons.description_outlined,
                                    title: 'Medical history',
                                    subtitle: 'Patient records and reports',
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        PatientProfileScreen.routeName,
                                        arguments: viewModel.toPatientItem(),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 12.h),

                                  // Previous consultation card
                                  _DetailsNavCard(
                                    icon: Icons.access_time_rounded,
                                    title: 'Previous consultation',
                                    subtitle: 'View past visits and summaries',
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Opening previous consultation summary...',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom actions: Reschedule + Start consultation
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!viewModel.isNewBooking) ...[
                                SizedBox(
                                  width: double.infinity,
                                  height: 50.h,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text('Reschedule consultation'),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFDDE3DA),
                                        width: 1,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(25.r),
                                      ),
                                    ),
                                    child: Text(
                                      'Reschedule',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10.h),
                              ],
                              ZemyoraPrimaryButton(
                                text: 'Start consultation',
                                isLoading: viewModel.isStartingConsultation,
                                onPressed: () async {
                                  final session =
                                      await viewModel.startConsultation();
                                  if (session != null && context.mounted) {
                                    Navigator.pushNamed(
                                      context,
                                      WaitingRoomScreen.routeName,
                                      arguments: WaitingRoomParams(
                                        patient: viewModel.toPatientItem(),
                                        appointmentId:
                                            viewModel.detail?.id ??
                                                viewModel.appointment.id,
                                        isAudioOnly:
                                            session.mode.toUpperCase() ==
                                                'AUDIO',
                                        session: session,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailsNavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DetailsNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFE5EAE4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                size: 20.sp,
                color: const Color(0xFF395644),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 19.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}
