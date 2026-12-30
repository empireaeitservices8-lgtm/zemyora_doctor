import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view_model/yoga_class_lobby_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaClassLobbyScreen extends StatefulWidget {
  static const routeName = '/YogaClassLobbyScreen';

  final YogaClassLobbyParams params;

  const YogaClassLobbyScreen({
    super.key,
    this.params = const YogaClassLobbyParams(),
  });

  @override
  State<YogaClassLobbyScreen> createState() => _YogaClassLobbyScreenState();
}

class _YogaClassLobbyScreenState extends State<YogaClassLobbyScreen> {
  late final YogaClassLobbyViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaClassLobbyViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.startPolling();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildPreviewContent(YogaClassLobbyViewModel viewModel) {
    if (!viewModel.cameraEnabled) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off_outlined,
              size: 62.sp,
              color: Colors.white70,
            ),
            SizedBox(height: 8.h),
            Text(
              'Camera is off',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      );
    }

    final thumb = viewModel.thumbnailUrl;
    if (thumb != null && thumb.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: CachedNetworkImage(
          imageUrl: thumb,
          width: double.infinity,
          height: 230.h,
          fit: BoxFit.cover,
          placeholder: (_, __) => Center(
            child: Icon(
              Icons.self_improvement_rounded,
              size: 62.sp,
              color: const Color(0xFF395644),
            ),
          ),
          errorWidget: (_, __, ___) => Center(
            child: Icon(
              Icons.self_improvement_rounded,
              size: 62.sp,
              color: const Color(0xFF395644),
            ),
          ),
        ),
      );
    }

    return Center(
      child: Icon(
        Icons.self_improvement_rounded,
        size: 62.sp,
        color: const Color(0xFF395644),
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
                child: Consumer<YogaClassLobbyViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Ready to teach',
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

                                // Camera preview box
                                Container(
                                  width: double.infinity,
                                  height: 230.h,
                                  decoration: BoxDecoration(
                                    color: viewModel.cameraEnabled
                                        ? const Color(0xFFDFEBD7)
                                        : const Color(0xFF283C30),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Stack(
                                    children: [
                                      _buildPreviewContent(viewModel),
                                      Positioned(
                                        right: 12.w,
                                        bottom: 12.h,
                                        child: Row(
                                          children: [
                                            _PreviewToggleChip(
                                              icon: viewModel.micEnabled
                                                  ? Icons.mic_none_rounded
                                                  : Icons.mic_off_rounded,
                                              isActive: viewModel.micEnabled,
                                              onTap: viewModel.toggleMic,
                                            ),
                                            SizedBox(width: 8.w),
                                            _PreviewToggleChip(
                                              icon: viewModel.cameraEnabled
                                                  ? Icons.videocam_outlined
                                                  : Icons.videocam_off_outlined,
                                              isActive: viewModel.cameraEnabled,
                                              onTap: viewModel.toggleCamera,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Live 5-second lobby sync loader bar
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 11.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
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
                                          SizedBox(
                                            width: 14.w,
                                            height: 14.w,
                                            child: viewModel.isSyncing
                                                ? const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: Color(0xFF395644),
                                                  )
                                                : Container(
                                                    margin: EdgeInsets.all(3.w),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Color(0xFF395644),
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: Text(
                                              viewModel.isSyncing
                                                  ? 'Checking waiting learners...'
                                                  : 'Refreshing lobby in ${viewModel.secondsRemaining}s',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF284233),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(4.r),
                                        child: LinearProgressIndicator(
                                          value: viewModel.isSyncing
                                              ? null
                                              : viewModel.pollProgress,
                                          minHeight: 4.5.h,
                                          backgroundColor:
                                              const Color(0xFFEDF2E8),
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                  Color>(
                                            Color(0xFF395644),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Camera & microphone card
                                _LobbyInfoCard(
                                  icon: Icons.videocam_outlined,
                                  title: 'Camera and microphone',
                                  subtitle: viewModel.mediaStatusLine,
                                ),
                                SizedBox(height: 12.h),

                                // Waiting learners card
                                _LobbyInfoCard(
                                  icon: Icons.people_outline_rounded,
                                  title: 'Waiting learners',
                                  subtitle: viewModel.waitingSubtitle,
                                ),
                                SizedBox(height: 12.h),

                                // Recording consent banner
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
                                              'Recording consent',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              viewModel.consentSubtitle,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF5C6B61),
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Start live class CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Start live class',
                            isLoading: viewModel.isStarting,
                            onPressed: () => viewModel.startLiveClass(context),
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

class _PreviewToggleChip extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _PreviewToggleChip({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF284636).withValues(alpha: 0.85)
              : const Color(0xFFB23F44),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18.sp, color: Colors.white),
      ),
    );
  }
}

class _LobbyInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _LobbyInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
        ],
      ),
    );
  }
}
