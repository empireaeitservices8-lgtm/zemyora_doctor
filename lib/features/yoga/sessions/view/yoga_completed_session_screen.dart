import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_participants_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_completed_session_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_participants_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaCompletedSessionScreen extends StatefulWidget {
  static const routeName = '/YogaCompletedSessionScreen';

  final YogaCompletedSessionParams params;

  const YogaCompletedSessionScreen({
    super.key,
    this.params = const YogaCompletedSessionParams(),
  });

  @override
  State<YogaCompletedSessionScreen> createState() =>
      _YogaCompletedSessionScreenState();
}

class _YogaCompletedSessionScreenState
    extends State<YogaCompletedSessionScreen> {
  late final YogaCompletedSessionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaCompletedSessionViewModel(session: widget.params);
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
                child: Consumer<YogaCompletedSessionViewModel>(
                  builder: (context, viewModel, _) {
                    final session = viewModel.session;
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 28.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 25.h),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Completed session',
                                      style: TextStyle(
                                        fontSize: 21.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      viewModel.subtitle,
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
                          SizedBox(height: 18.h),

                          // Cover hero
                          Container(
                            width: double.infinity,
                            height: 162.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDFEBD7),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.self_improvement_rounded,
                                size: 60.sp,
                                color: const Color(0xFF395644),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          Text(
                            session.title,
                            style: TextStyle(
                              fontSize: 17.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          SizedBox(height: 12.h),

                          // 3 summary metric cards
                          Row(
                            children: [
                              Expanded(
                                child: _CompletedStatBox(
                                  value: session.bookedCount.toString(),
                                  label: 'Booked',
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _CompletedStatBox(
                                  value: session.attendedCount.toString(),
                                  label: 'Attended',
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _CompletedStatBox(
                                  value: session.durationLabel,
                                  label: 'Duration',
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),

                          // Attendance record card
                          _CompletedActionCard(
                            icon: Icons.people_outline_rounded,
                            title: 'Attendance record',
                            subtitle: viewModel.attendanceSubtitle,
                            showChevron: true,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                YogaParticipantsScreen.routeName,
                                arguments: YogaParticipantsParams(
                                  sessionId: session.id,
                                  sessionTitle: session.title,
                                  bookedCount: session.bookedCount,
                                  capacity: session.bookedCount,
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 12.h),

                          // Session recording card
                          _CompletedActionCard(
                            icon: Icons.videocam_outlined,
                            title: 'Session recording',
                            subtitle: viewModel.recordingSubtitle,
                            showChevron: !viewModel.recordingConfirmed,
                            onTap: viewModel.recordingConfirmed
                                ? null
                                : viewModel.pickRecordingFile,
                          ),
                          SizedBox(height: 12.h),

                          // Confirm recording banner
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECF2E7),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 1.h),
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF283C30),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Confirm recording',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Confirm only a recording with required consent. Automatic upload starts after confirmation; admin approval is required before publication.',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: const Color(0xFF5C6B61),
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 22.h),

                          // Confirm & upload recording button
                          ZemyoraPrimaryButton(
                            text: viewModel.recordingConfirmed
                                ? 'Recording confirmed'
                                : 'Confirm & upload recording',
                            isLoading: viewModel.isLoading,
                            onPressed: viewModel.recordingConfirmed
                                ? null
                                : viewModel.confirmAndUploadRecording,
                          ),
                          SizedBox(height: 12.h),

                          // Back to sessions button
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: double.infinity,
                              height: 50.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25.r),
                                border: Border.all(
                                  color: const Color(0xFFE2E8E0),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Back to sessions',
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

class _CompletedStatBox extends StatelessWidget {
  final String value;
  final String label;

  const _CompletedStatBox({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF284233),
              height: 1.1,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5.sp,
              color: const Color(0xFF7B837E),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showChevron;
  final VoidCallback? onTap;

  const _CompletedActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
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
              child: Icon(icon, size: 20.sp, color: const Color(0xFF395644)),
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
                      color: const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: const Color(0xFF5D6660),
              ),
          ],
        ),
      ),
    );
  }
}
