import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/model/start_consultation_model.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/live_workspace_panel.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/video_consultation_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view_model/consultation_call_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';

class AudioConsultationScreen extends StatefulWidget {
  static const routeName = '/AudioConsultationScreen';

  final PatientItem patient;
  final int? appointmentId;
  final StartConsultationResponseModel? session;

  const AudioConsultationScreen({
    super.key,
    required this.patient,
    this.appointmentId,
    this.session,
  });

  @override
  State<AudioConsultationScreen> createState() =>
      _AudioConsultationScreenState();
}

class _AudioConsultationScreenState extends State<AudioConsultationScreen> {
  late final ConsultationCallViewModel _viewModel;

  static const List<double> _waveHeights = [
    12, 22, 16, 28, 34, 18, 26, 36, 20, 30, 24, 34, 16, 28, 22, 14, 24, 32,
    20, 28, 16, 12,
  ];

  @override
  void initState() {
    super.initState();
    _viewModel = ConsultationCallViewModel(
      patient: widget.patient,
      appointmentId: widget.appointmentId,
      session: widget.session,
      isAudioOnly: true,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF244031),
          body: SafeArea(
            child: Consumer<ConsultationCallViewModel>(
              builder: (context, viewModel, _) {
                return Column(
                  children: [
                    SizedBox(height: 10.h),
                    Text(
                      viewModel.patient.name,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 7.w,
                          height: 7.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFF8BD18B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          viewModel.connectionStatusText,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    if (viewModel.isWorkspaceOpen)
                      Expanded(
                        child: LiveWorkspacePanel(viewModel: viewModel),
                      )
                    else ...[
                      // Top-left Good connection pill
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDFECDB),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Text(
                              'Good connection',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF284233),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),

                      // Concentric Rings around Patient Avatar
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 196.w,
                            height: 196.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          Container(
                            width: 158.w,
                            height: 158.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          Container(
                            width: 124.w,
                            height: 124.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFDFECDB),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 3,
                              ),
                            ),
                            child: Icon(
                              Icons.person_rounded,
                              size: 66.sp,
                              color: const Color(0xFF395644),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 28.h),

                      // Audio waveform bars
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _waveHeights
                            .map(
                              (h) => Container(
                                width: 3.w,
                                height: h.h,
                                margin: EdgeInsets.symmetric(horizontal: 2.5.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE8D6)
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(3.r),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Audio consultation',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(flex: 3),

                      // Quick Actions Dock Panel
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF304D3D),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 36.w,
                                height: 3.5.h,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => viewModel.openWorkspace(
                                        LiveWorkspaceTab.history,
                                      ),
                                      child: Container(
                                        height: 46.h,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF3E5D4C),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.description_outlined,
                                              size: 18.sp,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              'Patient chart',
                                              style: TextStyle(
                                                fontSize: 12.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => viewModel.openWorkspace(
                                        LiveWorkspaceTab.prescription,
                                      ),
                                      child: Container(
                                        height: 46.h,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDCE8D6),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.edit_outlined,
                                              size: 17.sp,
                                              color: const Color(0xFF1E2421),
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              'Write prescription',
                                              style: TextStyle(
                                                fontSize: 12.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // Bottom 5-Control Row
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 14.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _AudioControlButton(
                            icon: viewModel.isMuted
                                ? Icons.mic_off_outlined
                                : Icons.mic_none_rounded,
                            label: 'Mute',
                            backgroundColor: viewModel.isMuted
                                ? Colors.white.withValues(alpha: 0.3)
                                : const Color(0xFF3E5D4C),
                            onTap: viewModel.toggleMute,
                          ),
                          _AudioControlButton(
                            icon: Icons.videocam_off_outlined,
                            label: 'Camera off',
                            backgroundColor: const Color(0xFF3E5D4C),
                            onTap: () {
                              Navigator.pushReplacementNamed(
                                context,
                                VideoConsultationScreen.routeName,
                                arguments: ConsultationCallParams(
                                  patient: widget.patient,
                                  appointmentId: widget.appointmentId,
                                  session: widget.session,
                                ),
                              );
                            },
                          ),
                          _AudioControlButton(
                            icon: Icons.videocam_outlined,
                            label: 'Video',
                            backgroundColor: const Color(0xFF3E5D4C),
                            onTap: () {
                              Navigator.pushReplacementNamed(
                                context,
                                VideoConsultationScreen.routeName,
                                arguments: ConsultationCallParams(
                                  patient: widget.patient,
                                  appointmentId: widget.appointmentId,
                                  session: widget.session,
                                ),
                              );
                            },
                          ),
                          _AudioControlButton(
                            icon: Icons.present_to_all_outlined,
                            label: 'Share',
                            backgroundColor: const Color(0xFF3E5D4C),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Screen sharing started'),
                                ),
                              );
                            },
                          ),
                          _AudioControlButton(
                            icon: Icons.call_end_rounded,
                            label: 'End',
                            backgroundColor: const Color(0xFFA94442),
                            onTap: () => viewModel.endCall(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _AudioControlButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor,
            ),
            child: Icon(
              icon,
              size: 21.sp,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
