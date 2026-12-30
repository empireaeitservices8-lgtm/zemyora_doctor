import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view/yoga_class_lobby_screen.dart';
import 'package:zemyora_doctor/features/yoga/live_class/view_model/yoga_class_lobby_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/create_yoga_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_participants_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_participants_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_session_details_view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaSessionDetailsScreen extends StatefulWidget {
  static const routeName = '/YogaSessionDetailsScreen';

  final YogaSessionDetailsParams params;

  const YogaSessionDetailsScreen({
    super.key,
    this.params = const YogaSessionDetailsParams(),
  });

  @override
  State<YogaSessionDetailsScreen> createState() =>
      _YogaSessionDetailsScreenState();
}

class _YogaSessionDetailsScreenState extends State<YogaSessionDetailsScreen> {
  late final YogaSessionDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaSessionDetailsViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchSessionDetails();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showCancelSessionSheet(BuildContext context) {
    final reasonController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            12.h,
            24.w,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24.h,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6DCD3),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Cancel session?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'All booked learners will be notified. Eligible refunds follow the platform policy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: const Color(0xFF6B736E),
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 18.h),
                CustomTextField(
                  padding: EdgeInsets.zero,
                  label: 'Reason for cancellation',
                  hint: 'Instructor unavailable',
                  controller: reasonController,
                  borderRadius: 14.r,
                ),
                SizedBox(height: 20.h),
                GestureDetector(
                  onTap: () => Navigator.pop(sheetCtx),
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
                      'Keep session',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      showToast('Session cancelled. Learners notified.');
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB23F44),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                    ),
                    child: Text(
                      'Confirm cancellation',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(reasonController.dispose);
  }

  Widget _buildHeroBanner(String? thumbnailUrl) {
    final placeholder = Container(
      width: double.infinity,
      height: 168.h,
      decoration: BoxDecoration(
        color: const Color(0xFFDFEBD7),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: Icon(
          Icons.self_improvement_rounded,
          size: 64.sp,
          color: const Color(0xFF395644),
        ),
      ),
    );

    if (thumbnailUrl == null || thumbnailUrl.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: CachedNetworkImage(
        imageUrl: thumbnailUrl,
        width: double.infinity,
        height: 168.h,
        fit: BoxFit.cover,
        placeholder: (_, __) => placeholder,
        errorWidget: (_, __, ___) => placeholder,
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
                child: Consumer<YogaSessionDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: () =>
                          viewModel.fetchSessionDetails(showLoader: false),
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
                                        'Session details',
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

                            if (viewModel.isLoading && viewModel.detail == null)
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
                                viewModel.detail == null)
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
                                          viewModel.fetchSessionDetails(),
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
                              // Hero cover banner
                              _buildHeroBanner(viewModel.thumbnailUrl),
                              SizedBox(height: 16.h),

                              // Session title & tags
                              Text(
                                viewModel.title,
                                style: TextStyle(
                                  fontSize: 18.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                  letterSpacing: -0.2,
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
                              SizedBox(height: 10.h),
                              Wrap(
                                spacing: 8.w,
                                runSpacing: 6.h,
                                children: [
                                  if (viewModel.category.isNotEmpty)
                                    _TagPill(label: viewModel.category),
                                  if (viewModel.level.isNotEmpty)
                                    _TagPill(label: viewModel.level),
                                  if (viewModel.format.isNotEmpty)
                                    _TagPill(label: viewModel.format),
                                ],
                              ),
                              SizedBox(height: 16.h),

                              // Schedule card
                              _SessionInfoCard(
                                icon: Icons.calendar_today_outlined,
                                title: viewModel.timeRange,
                                subtitle: viewModel.dateFull,
                              ),
                              SizedBox(height: 12.h),

                              // Participants card
                              _SessionInfoCard(
                                icon: Icons.people_outline_rounded,
                                title: 'Participants',
                                subtitle: viewModel.participantsSubtitle,
                                showChevron: true,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    YogaParticipantsScreen.routeName,
                                    arguments: YogaParticipantsParams(
                                      sessionId: viewModel.sessionId,
                                      sessionTitle: viewModel.title,
                                      bookedCount: viewModel.bookedCount,
                                      capacity: viewModel.capacity,
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),

                              // Session fee card
                              _SessionInfoCard(
                                icon: Icons.account_balance_wallet_outlined,
                                title: 'Session fee',
                                subtitle: viewModel.feeSubtitle,
                              ),

                              if (viewModel.isCancelled &&
                                  viewModel.cancellationReason.isNotEmpty) ...[
                                SizedBox(height: 12.h),
                                _SessionInfoCard(
                                  icon: Icons.event_busy_outlined,
                                  title: 'Cancellation reason',
                                  subtitle: viewModel.cancellationReason,
                                ),
                              ],

                              if (!viewModel.isCancelled) ...[
                                SizedBox(height: 24.h),

                                // Start live class CTA
                                Opacity(
                                  opacity: viewModel.canStart ? 1.0 : 0.65,
                                  child: ZemyoraPrimaryButton(
                                    text: 'Start live class',
                                    onPressed: () {
                                      if (!viewModel.canStart) {
                                        showToast(
                                          'Start becomes available at scheduled time',
                                        );
                                        return;
                                      }
                                      Navigator.pushNamed(
                                        context,
                                        YogaClassLobbyScreen.routeName,
                                        arguments: YogaClassLobbyParams(
                                          sessionId: viewModel.sessionId,
                                          title: viewModel.title,
                                          timeLabel: viewModel.timeRange,
                                          waitingCount: viewModel.bookedCount,
                                          consentedCount: viewModel.bookedCount,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Edit & Cancel secondary buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SecondaryPillButton(
                                        label: 'Edit session',
                                        onTap: () async {
                                          final updated =
                                              await Navigator.pushNamed(
                                            context,
                                            CreateYogaSessionScreen.routeName,
                                            arguments: CreateYogaSessionParams(
                                              isEdit: true,
                                              existingSession: viewModel.detail,
                                            ),
                                          );
                                          if (updated == true && mounted) {
                                            viewModel.fetchSessionDetails();
                                          }
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _SecondaryPillButton(
                                        label: 'Cancel session',
                                        onTap: () =>
                                            _showCancelSessionSheet(context),
                                      ),
                                    ),
                                  ],
                                ),
                                if (!viewModel.canStart) ...[
                                  SizedBox(height: 14.h),
                                  Center(
                                    child: Text(
                                      'Start becomes available at scheduled time',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: const Color(0xFF7B837E),
                                      ),
                                    ),
                                  ),
                                ],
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

class _TagPill extends StatelessWidget {
  final String label;

  const _TagPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE4EFE1),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF284233),
        ),
      ),
    );
  }
}

class _SessionInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showChevron;
  final VoidCallback? onTap;

  const _SessionInfoCard({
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

class _SecondaryPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SecondaryPillButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFE2E8E0), width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E2421),
          ),
        ),
      ),
    );
  }
}
