import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view_model/yoga_live_class_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_participants_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_participants_view_model.dart';

class YogaLiveClassScreen extends StatefulWidget {
  static const routeName = '/YogaLiveClassScreen';

  final YogaLiveClassParams params;

  const YogaLiveClassScreen({
    super.key,
    this.params = const YogaLiveClassParams(),
  });

  @override
  State<YogaLiveClassScreen> createState() => _YogaLiveClassScreenState();
}

class _YogaLiveClassScreenState extends State<YogaLiveClassScreen> {
  late final YogaLiveClassViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaLiveClassViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openParticipants(BuildContext context) {
    Navigator.pushNamed(
      context,
      YogaParticipantsScreen.routeName,
      arguments: YogaParticipantsParams(
        sessionId: _viewModel.params.sessionId,
        sessionTitle: _viewModel.params.title,
        bookedCount: _viewModel.params.participantCount,
        capacity: _viewModel.params.capacity,
      ),
    );
  }

  Widget _buildMainStage(YogaLiveClassViewModel viewModel) {
    final engine = viewModel.agoraEngine;
    if (viewModel.isCameraOn && engine != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22.r),
        child: AgoraVideoView(
          controller: VideoViewController(
            rtcEngine: engine,
            canvas: const VideoCanvas(uid: 0),
          ),
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (viewModel.isConnecting)
            const CircularProgressIndicator(
              color: Color(0xFF395644),
              strokeWidth: 2.5,
            )
          else
            Icon(
              viewModel.isCameraOn
                  ? Icons.self_improvement_rounded
                  : Icons.videocam_off_outlined,
              size: 74.sp,
              color: viewModel.isCameraOn
                  ? const Color(0xFF395644)
                  : Colors.white54,
            ),
          if (!viewModel.isCameraOn) ...[
            SizedBox(height: 8.h),
            Text(
              'Your camera is off',
              style: TextStyle(
                fontSize: 12.5.sp,
                color: Colors.white70,
              ),
            ),
          ] else if (viewModel.isConnecting) ...[
            SizedBox(height: 10.h),
            Text(
              'Connecting to live class...',
              style: TextStyle(
                fontSize: 12.5.sp,
                color: const Color(0xFF395644),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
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
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF223C2E),
          body: SafeArea(
            child: Consumer<YogaLiveClassViewModel>(
              builder: (context, viewModel, _) {
                final remoteUids = viewModel.remoteUids;
                final engine = viewModel.agoraEngine;

                return Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
                  child: Column(
                    children: [
                      // Title + live timer
                      Text(
                        viewModel.params.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Live • ${viewModel.formattedTimer}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFFC8D7C8),
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // Main instructor video feed area
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: viewModel.isCameraOn
                                ? const Color(0xFFDCE7D5)
                                : const Color(0xFF1A2F24),
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildMainStage(viewModel),

                              // Top-left Recording pill
                              if (viewModel.isRecording)
                                Positioned(
                                  top: 12.h,
                                  left: 12.w,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 7.w,
                                          height: 7.w,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFB23F44),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          'Recording',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              // Top-right Signal pill + Flip camera
                              Positioned(
                                top: 12.h,
                                right: 12.w,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (viewModel.isCameraOn && engine != null)
                                      GestureDetector(
                                        onTap: viewModel.switchCamera,
                                        child: Container(
                                          margin: EdgeInsets.only(right: 8.w),
                                          width: 32.w,
                                          height: 32.w,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF223C2E)
                                                .withValues(alpha: 0.78),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.cameraswitch_outlined,
                                            size: 16.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(18.r),
                                      ),
                                      child: Text(
                                        viewModel.signalStatusLabel,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Bottom-left You • Instructor badge
                              Positioned(
                                left: 12.w,
                                bottom: 12.h,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 8.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF223C2E)
                                        .withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                  child: Text(
                                    'You • Instructor',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // Participants strip card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF325040),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${viewModel.activeParticipantCount} ${viewModel.activeParticipantCount == 1 ? 'participant' : 'participants'}',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _openParticipants(context),
                                  child: Text(
                                    'View all ›',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFD4E0D4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            if (remoteUids.isEmpty)
                              Row(
                                children: [
                                  Icon(
                                    Icons.people_outline_rounded,
                                    size: 16.sp,
                                    color: const Color(0xFFC8D7C8),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      'Waiting for learners to join the live room...',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: const Color(0xFFC8D7C8),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              SizedBox(
                                height: 54.h,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: remoteUids.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: 10.w),
                                  itemBuilder: (_, index) {
                                    final uid = remoteUids[index];
                                    return Container(
                                      width: 86.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF476656),
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          if (engine != null)
                                            AgoraVideoView(
                                              controller:
                                                  VideoViewController.remote(
                                                rtcEngine: engine,
                                                canvas: VideoCanvas(uid: uid),
                                                connection: RtcConnection(
                                                  channelId: viewModel
                                                      .resolvedChannelId,
                                                ),
                                              ),
                                            ),
                                          Positioned(
                                            left: 6.w,
                                            bottom: 4.h,
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 6.w,
                                                vertical: 2.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withValues(alpha: 0.45),
                                                borderRadius:
                                                    BorderRadius.circular(6.r),
                                              ),
                                              child: Text(
                                                'Learner ${index + 1}',
                                                style: TextStyle(
                                                  fontSize: 9.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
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
                      SizedBox(height: 16.h),

                      // 4 Circular live controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _LiveControlCircle(
                            icon: viewModel.isMuted
                                ? Icons.mic_off_rounded
                                : Icons.mic_none_rounded,
                            label: 'Mute',
                            isHighlighted: viewModel.isMuted,
                            onTap: viewModel.toggleMute,
                          ),
                          _LiveControlCircle(
                            icon: viewModel.isCameraOn
                                ? Icons.videocam_outlined
                                : Icons.videocam_off_outlined,
                            label: 'Camera',
                            isHighlighted: !viewModel.isCameraOn,
                            onTap: viewModel.toggleCamera,
                          ),
                          _LiveControlCircle(
                            icon: Icons.fiber_manual_record_rounded,
                            label: 'Record',
                            iconColor: viewModel.isRecording
                                ? const Color(0xFFFF6B6B)
                                : Colors.white,
                            onTap: viewModel.toggleRecording,
                          ),
                          _LiveControlCircle(
                            icon: Icons.people_outline_rounded,
                            label: 'People',
                            onTap: () => _openParticipants(context),
                          ),
                        ],
                      ),
                      SizedBox(height: 18.h),

                      // End session button
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: viewModel.isEnding
                              ? null
                              : () => viewModel.endSession(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB23F44),
                            disabledBackgroundColor:
                                const Color(0xFFB23F44).withValues(alpha: 0.7),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.r),
                            ),
                          ),
                          child: viewModel.isEnding
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'End session',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}

class _LiveControlCircle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isHighlighted;
  final Color? iconColor;
  final VoidCallback onTap;

  const _LiveControlCircle({
    required this.icon,
    required this.label,
    this.isHighlighted = false,
    this.iconColor,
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
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: isHighlighted
                  ? const Color(0xFFB23F44)
                  : const Color(0xFF3E5C4C),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 22.sp,
              color: iconColor ?? Colors.white,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: const Color(0xFFD4E0D4),
            ),
          ),
        ],
      ),
    );
  }
}
