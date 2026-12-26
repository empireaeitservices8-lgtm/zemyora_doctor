import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/consultation/view/audio_consultation_screen.dart';
import 'package:zemyora_doctor/features/consultation/view/live_workspace_panel.dart';
import 'package:zemyora_doctor/features/consultation/view_model/consultation_call_view_model.dart';
import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';

class VideoConsultationScreen extends StatefulWidget {
  static const routeName = '/VideoConsultationScreen';

  final PatientItem patient;

  const VideoConsultationScreen({
    super.key,
    required this.patient,
  });

  @override
  State<VideoConsultationScreen> createState() =>
      _VideoConsultationScreenState();
}

class _VideoConsultationScreenState extends State<VideoConsultationScreen> {
  late final ConsultationCallViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConsultationCallViewModel(patient: widget.patient);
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
                final firstName = viewModel.patient.name.split(' ').first;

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
                          'Connected • ${viewModel.formattedDuration}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    // Either full-screen video OR split PiP + Live Workspace Panel (31A)
                    if (viewModel.isWorkspaceOpen) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: SizedBox(
                          height: 118.h,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFDCD8C9),
                                          Color(0xFFBFB8A2),
                                        ],
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: Icon(
                                            Icons.person_rounded,
                                            size: 52.sp,
                                            color: const Color(0xFF395644),
                                          ),
                                        ),
                                        Positioned(
                                          left: 8.w,
                                          bottom: 8.h,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 3.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF223A2D)
                                                  .withValues(alpha: 0.88),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: Text(
                                              firstName,
                                              style: TextStyle(
                                                fontSize: 10.5.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                flex: 4,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (viewModel.isCameraOn)
                                        Image.asset(
                                          'assets/images/doctor_workspace.jpg',
                                          fit: BoxFit.cover,
                                        )
                                      else
                                        Container(
                                          color: const Color(0xFF304D3D),
                                          child: Icon(
                                            Icons.videocam_off_outlined,
                                            color: Colors.white
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                      Positioned(
                                        left: 8.w,
                                        right: 8.w,
                                        bottom: 8.h,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 3.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF223A2D)
                                                .withValues(alpha: 0.9),
                                            borderRadius:
                                                BorderRadius.circular(10.r),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            'You',
                                            style: TextStyle(
                                              fontSize: 10.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Expanded(
                        child: LiveWorkspacePanel(viewModel: viewModel),
                      ),
                    ] else ...[
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22.r),
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFDCD8C9),
                                    Color(0xFFBFB8A2),
                                  ],
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Container(
                                      width: 112.w,
                                      height: 112.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFDFECDB),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.person_rounded,
                                        size: 62.sp,
                                        color: const Color(0xFF395644),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 12.h,
                                    left: 12.w,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDFECDB)
                                            .withValues(alpha: 0.94),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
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
                                  Positioned(
                                    top: 12.h,
                                    right: 12.w,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14.r),
                                      child: Container(
                                        width: 88.w,
                                        height: 114.h,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF223A2D),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.65),
                                            width: 1.5,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                        ),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            if (viewModel.isCameraOn)
                                              Image.asset(
                                                'assets/images/doctor_workspace.jpg',
                                                fit: BoxFit.cover,
                                              )
                                            else
                                              Center(
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                      bottom: 18.h),
                                                  child: Icon(
                                                    Icons.videocam_off_outlined,
                                                    size: 28.sp,
                                                    color: Colors.white
                                                        .withValues(alpha: 0.7),
                                                  ),
                                                ),
                                              ),
                                            Positioned(
                                              left: 8.w,
                                              right: 8.w,
                                              bottom: 6.h,
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF223A2D)
                                                      .withValues(alpha: 0.9),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.r),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  'You',
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),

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

                    // Bottom 5-Control Bar (always visible)
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 14.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _CallControlButton(
                            icon: viewModel.isMuted
                                ? Icons.mic_off_outlined
                                : Icons.mic_none_rounded,
                            label: 'Mute',
                            backgroundColor: viewModel.isMuted
                                ? Colors.white.withValues(alpha: 0.3)
                                : const Color(0xFF3E5D4C),
                            onTap: viewModel.toggleMute,
                          ),
                          _CallControlButton(
                            icon: viewModel.isCameraOn
                                ? Icons.videocam_outlined
                                : Icons.videocam_off_outlined,
                            label: 'Camera',
                            backgroundColor: viewModel.isCameraOn
                                ? const Color(0xFF3E5D4C)
                                : Colors.white.withValues(alpha: 0.3),
                            onTap: viewModel.toggleCamera,
                          ),
                          _CallControlButton(
                            icon: Icons.call_outlined,
                            label: 'Audio',
                            backgroundColor: const Color(0xFF3E5D4C),
                            onTap: () {
                              Navigator.pushReplacementNamed(
                                context,
                                AudioConsultationScreen.routeName,
                                arguments: widget.patient,
                              );
                            },
                          ),
                          _CallControlButton(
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
                          _CallControlButton(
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

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CallControlButton({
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
