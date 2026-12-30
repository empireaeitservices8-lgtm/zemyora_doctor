import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/audio_consultation_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/video_consultation_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view_model/consultation_call_view_model.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view_model/waiting_room_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/patient_profile_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';

class WaitingRoomParams {
  final PatientItem patient;
  final int? appointmentId;
  final bool isAudioOnly;
  final StartConsultationResponseModel? session;

  const WaitingRoomParams({
    required this.patient,
    this.appointmentId,
    this.isAudioOnly = false,
    this.session,
  });
}

class WaitingRoomScreen extends StatefulWidget {
  static const routeName = '/WaitingRoomScreen';

  final WaitingRoomParams params;

  const WaitingRoomScreen({
    super.key,
    required this.params,
  });

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  late final WaitingRoomViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WaitingRoomViewModel(
      patient: widget.params.patient,
      appointmentId: widget.params.appointmentId,
      isAudioOnly: widget.params.isAudioOnly,
      initialSession: widget.params.session,
      onAutoJoinCall: (session) {
        if (!mounted) return;
        _openLiveCall(context, session);
      },
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openLiveCall(
    BuildContext context,
    StartConsultationResponseModel? session,
  ) {
    final useAudio = session != null
        ? session.mode.toUpperCase() == 'AUDIO'
        : widget.params.isAudioOnly;
    Navigator.pushReplacementNamed(
      context,
      useAudio
          ? AudioConsultationScreen.routeName
          : VideoConsultationScreen.routeName,
      arguments: ConsultationCallParams(
        patient: widget.params.patient,
        appointmentId: widget.params.appointmentId,
        session: session,
      ),
    );
  }

  Future<void> _enterCall(BuildContext context) async {
    final session = await _viewModel.startAndJoinConsultation();
    if (!context.mounted) return;
    if (widget.params.appointmentId != null && session == null) {
      return;
    }
    _openLiveCall(context, session);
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
                child: Consumer<WaitingRoomViewModel>(
                  builder: (context, viewModel, _) {
                    final modeText = viewModel.isAudioOnly
                        ? 'Audio consultation'
                        : 'Video consultation';

                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
                                // Header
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
                                            'Waiting room',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            '$modeText • ${viewModel.patient.name}',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),

                                // Doctor camera preview card (tap to enter live call)
                                GestureDetector(
                                  onTap: () => _enterCall(context),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24.r),
                                    child: Container(
                                      width: double.infinity,
                                      height: 300.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6EBE2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.05),
                                            blurRadius: 16,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Image.asset(
                                        'assets/images/doctor_workspace.jpg',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 18.h),

                                // You are in the room banner + 5-second polling progress bar
                                GestureDetector(
                                  onTap: () => _enterCall(context),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECF2E7),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(top: 1.h),
                                              child: Icon(
                                                viewModel.isConnectingToCall ||
                                                        viewModel.patientJoined
                                                    ? Icons.check_circle_rounded
                                                    : Icons.access_time_rounded,
                                                size: 20.sp,
                                                color: const Color(0xFF395644),
                                              ),
                                            ),
                                            SizedBox(width: 10.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    viewModel
                                                        .waitingStatusTitle,
                                                    style: TextStyle(
                                                      fontSize: 13.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                          0xFF1E2421),
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    viewModel
                                                        .waitingStatusMessage,
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      color: const Color(
                                                          0xFF5C6B61),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (widget.params.appointmentId !=
                                            null) ...[
                                          SizedBox(height: 12.h),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(4.r),
                                            child: LinearProgressIndicator(
                                              value: viewModel.isCheckingStatus
                                                  ? null
                                                  : viewModel.loaderProgress,
                                              minHeight: 4.h,
                                              backgroundColor:
                                                  const Color(0xFFD5E1CE),
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                      Color>(
                                                Color(0xFF395644),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 6.h),
                                          Text(
                                            viewModel.loaderCaption,
                                            style: TextStyle(
                                              fontSize: 10.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF4F5A53),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Patient chart card
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      PatientProfileScreen.routeName,
                                      arguments: viewModel.patient,
                                    );
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: const Color(0xFFE5EAE4),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 42.w,
                                          height: 42.w,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEEF3EB),
                                            borderRadius:
                                                BorderRadius.circular(10.r),
                                          ),
                                          child: Icon(
                                            Icons.description_outlined,
                                            size: 20.sp,
                                            color: const Color(0xFF395644),
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Patient chart',
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                'Review previous visits while waiting',
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF7B837E),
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
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom actions: Join consultation (for testing) + Leave waiting room
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 50.h,
                                child: ElevatedButton(
                                  onPressed: viewModel.isLoading
                                      ? null
                                      : () => _enterCall(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF395644),
                                    disabledBackgroundColor:
                                        const Color(0xFF395644)
                                            .withValues(alpha: 0.55),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25.r),
                                    ),
                                  ),
                                  child: viewModel.isLoading
                                      ? SizedBox(
                                          width: 22.w,
                                          height: 22.w,
                                          child:
                                              const CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Text(
                                          'Join consultation',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              SizedBox(
                                width: double.infinity,
                                height: 50.h,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Color(0xFFDDE3DA),
                                      width: 1,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25.r),
                                    ),
                                  ),
                                  child: Text(
                                    'Leave waiting room',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                ),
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
