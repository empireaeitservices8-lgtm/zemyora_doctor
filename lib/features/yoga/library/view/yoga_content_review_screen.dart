import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_upload_content_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view_model/yoga_content_review_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaContentReviewScreen extends StatefulWidget {
  static const routeName = '/YogaContentReviewScreen';

  final YogaContentReviewParams params;

  const YogaContentReviewScreen({
    super.key,
    this.params = const YogaContentReviewParams(),
  });

  @override
  State<YogaContentReviewScreen> createState() =>
      _YogaContentReviewScreenState();
}

class _YogaContentReviewScreenState extends State<YogaContentReviewScreen> {
  late final YogaContentReviewViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaContentReviewViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchContentDetail(showLoader: _viewModel.item == null);
    });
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
                child: Consumer<YogaContentReviewViewModel>(
                  builder: (context, viewModel, _) {
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: () =>
                          viewModel.fetchContentDetail(showLoader: false),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Review content',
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

                            if (viewModel.isFetching && viewModel.item == null)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 120.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF395644),
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              )
                            else if (viewModel.errorMessage != null &&
                                viewModel.item == null)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 28.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      size: 30.sp,
                                      color: const Color(0xFF8C9790),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      viewModel.errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: const Color(0xFF6B736E),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    TextButton(
                                      onPressed: () =>
                                          viewModel.fetchContentDetail(),
                                      child: Text(
                                        'Retry',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF395644),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
                              // Inline Video Preview Player
                              _YogaInlineVideoPlayer(
                                fileUrl: viewModel.fileUrl,
                                localFilePath: viewModel.localMediaPath,
                              ),
                              SizedBox(height: 16.h),

                              Text(
                                viewModel.title,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              if (viewModel.description.isNotEmpty) ...[
                                SizedBox(height: 6.h),
                                Text(
                                  viewModel.description,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: const Color(0xFF6B736E),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                              SizedBox(height: 8.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE4EFE1),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Text(
                                  viewModel.statusBadgeLabel,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF284233),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Category & duration card
                              _ReviewInfoCard(
                                icon: Icons.videocam_outlined,
                                title: viewModel.categoryLevelTitle,
                                subtitle: viewModel.durationSourceSubtitle,
                              ),
                              SizedBox(height: 12.h),

                              // Course & access card
                              _ReviewInfoCard(
                                icon: Icons.menu_book_outlined,
                                title: 'Course & access',
                                subtitle: viewModel.courseAccessSubtitle,
                              ),
                              SizedBox(height: 14.h),

                              // Warm amber Admin approval required banner
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8EAD3),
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
                                        color: const Color(0xFF8C561B),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Admin approval required',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF7A4A16),
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'After processing and consent confirmation, submit for approval. Status appears in the Library.',
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF8A5A23),
                                              height: 1.45,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24.h),

                              // Edit details secondary button
                              GestureDetector(
                                onTap: () async {
                                  if (viewModel.item == null) {
                                    Navigator.pop(context);
                                    return;
                                  }
                                  final updated = await Navigator.pushNamed(
                                    context,
                                    YogaUploadContentScreen.routeName,
                                    arguments: YogaUploadContentParams(
                                      isEdit: true,
                                      existingItem: viewModel.item,
                                    ),
                                  );
                                  if (updated is YogaLibraryItemModel &&
                                      mounted) {
                                    viewModel.applyUpdatedItem(updated);
                                  }
                                },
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
                                    'Edit details',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                ),
                              ),
                              if (viewModel.canSubmit) ...[
                                SizedBox(height: 12.h),

                                // Submit for approval primary CTA
                                ZemyoraPrimaryButton(
                                  text: 'Submit for approval',
                                  isLoading: viewModel.isLoading,
                                  onPressed: () =>
                                      viewModel.submitForApproval(context),
                                ),
                              ],
                            ],
                          ],
                        ),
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

class _YogaInlineVideoPlayer extends StatefulWidget {
  final String? fileUrl;
  final String? localFilePath;

  const _YogaInlineVideoPlayer({
    this.fileUrl,
    this.localFilePath,
  });

  @override
  State<_YogaInlineVideoPlayer> createState() => _YogaInlineVideoPlayerState();
}

class _YogaInlineVideoPlayerState extends State<_YogaInlineVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitializing = false;
  bool _isMuted = false;
  String? _error;
  String? _activeSource;

  String? get _resolvedSource {
    if (widget.fileUrl != null && widget.fileUrl!.trim().isNotEmpty) {
      return widget.fileUrl!.trim();
    }
    if (widget.localFilePath != null &&
        widget.localFilePath!.trim().isNotEmpty &&
        File(widget.localFilePath!.trim()).existsSync()) {
      return widget.localFilePath!.trim();
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _initControllerIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _YogaInlineVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_resolvedSource != _activeSource) {
      _initControllerIfNeeded();
    }
  }

  Future<void> _initControllerIfNeeded() async {
    final source = _resolvedSource;
    if (source == null || source == _activeSource) return;

    _activeSource = source;
    final oldController = _controller;
    _controller = null;
    if (oldController != null) {
      oldController.removeListener(_onVideoTick);
      await oldController.dispose();
    }

    if (!mounted) return;
    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      final VideoPlayerController controller;
      if (source.startsWith('http://') || source.startsWith('https://')) {
        controller = VideoPlayerController.networkUrl(
          Uri.parse(Uri.encodeFull(source)),
          httpHeaders: const {'Accept': '*/*'},
        );
      } else {
        controller = VideoPlayerController.file(File(source));
      }

      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(1.0);
      controller.addListener(_onVideoTick);
      if (!mounted) {
        controller.removeListener(_onVideoTick);
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _isInitializing = false;
      });
    } catch (e) {
      debugPrint('[VIDEO_PLAYER] Failed to initialize ($source): $e');
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _error = 'Unable to load video preview.';
      });
    }
  }

  void _onVideoTick() {
    if (mounted) setState(() {});
  }

  void _togglePlayPause() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      if (controller.value.position >= controller.value.duration &&
          controller.value.duration > Duration.zero) {
        controller.seekTo(Duration.zero);
      }
      controller.play();
    }
    setState(() {});
  }

  void _toggleMute() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    _isMuted = !_isMuted;
    controller.setVolume(_isMuted ? 0.0 : 1.0);
    setState(() {});
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:$mins:$secs';
    }
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isReady = controller != null && controller.value.isInitialized;
    final isPlaying = isReady && controller.value.isPlaying;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        width: double.infinity,
        height: 204.h,
        color: isReady ? Colors.black : const Color(0xFFDFEBD7),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isReady)
              GestureDetector(
                onTap: _togglePlayPause,
                behavior: HitTestBehavior.opaque,
                child: ColoredBox(
                  color: Colors.black,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio > 0
                          ? controller.value.aspectRatio
                          : 16 / 9,
                      child: VideoPlayer(controller),
                    ),
                  ),
                ),
              )
            else if (_isInitializing)
              const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF395644),
                  strokeWidth: 2.5,
                ),
              )
            else if (_error != null)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.videocam_off_outlined,
                      size: 30.sp,
                      color: const Color(0xFF5C6B61),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _error!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF5C6B61),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () {
                            _activeSource = null;
                            _initControllerIfNeeded();
                          },
                          child: Text(
                            'Retry',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF395644),
                            ),
                          ),
                        ),
                        if (widget.fileUrl != null &&
                            widget.fileUrl!.isNotEmpty)
                          TextButton(
                            onPressed: () async {
                              final uri = Uri.tryParse(widget.fileUrl!);
                              if (uri != null) {
                                await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                              }
                            },
                            child: Text(
                              'Open externally',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF395644),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 54.w,
                      height: 54.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFF284636),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow_outlined,
                        size: 30.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'No media file attached',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: const Color(0xFF5C6B61),
                      ),
                    ),
                  ],
                ),
              ),

            // Center Play/Pause overlay button
            if (isReady && !isPlaying)
              Center(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    width: 54.w,
                    height: 54.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF284636).withValues(alpha: 0.88),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 32.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Bottom controls overlay when video is ready
            if (isReady)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 10.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        colors: const VideoProgressColors(
                          playedColor: Color(0xFFDCE7D5),
                          bufferedColor: Colors.white38,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 20.sp,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '${_formatDuration(controller.value.position)} / ${_formatDuration(controller.value.duration)}',
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _toggleMute,
                            child: Icon(
                              _isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              size: 19.sp,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReviewInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ReviewInfoCard({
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
                    height: 1.35,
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
