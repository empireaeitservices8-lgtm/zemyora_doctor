import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/create_yoga_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_completed_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_session_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_completed_session_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_session_details_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_sessions_view_model.dart';

class YogaSessionsScreen extends StatefulWidget {
  final bool isActive;

  const YogaSessionsScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<YogaSessionsScreen> createState() => _YogaSessionsScreenState();
}

class _YogaSessionsScreenState extends State<YogaSessionsScreen> {
  late final YogaSessionsViewModel _viewModel;

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    _viewModel = YogaSessionsViewModel();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _viewModel.fetchSessions();
      });
    }
  }

  @override
  void didUpdateWidget(covariant YogaSessionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchSessions(showLoader: !_viewModel.hasLoadedOnce);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openCreateSession() async {
    final created = await Navigator.pushNamed(
      context,
      CreateYogaSessionScreen.routeName,
    );
    if (created == true && mounted) {
      _viewModel.fetchSessions();
    }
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
        child: SafeArea(
          bottom: false,
          child: Consumer<YogaSessionsViewModel>(
            builder: (context, viewModel, _) {
              final sessions = viewModel.sessions;
              return Stack(
                children: [
                  RefreshIndicator(
                    color: const Color(0xFF395644),
                    onRefresh: () =>
                        viewModel.fetchSessions(showLoader: false),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 170.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My sessions',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            'Choose a day to view bookings',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Month header + week arrows
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                viewModel.monthYearLabel,
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: viewModel.previousWeek,
                                    behavior: HitTestBehavior.opaque,
                                    child: Padding(
                                      padding: EdgeInsets.all(4.w),
                                      child: Icon(
                                        Icons.chevron_left_rounded,
                                        size: 22.sp,
                                        color: const Color(0xFF283C30),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  GestureDetector(
                                    onTap: viewModel.nextWeek,
                                    behavior: HitTestBehavior.opaque,
                                    child: Padding(
                                      padding: EdgeInsets.all(4.w),
                                      child: Icon(
                                        Icons.chevron_right_rounded,
                                        size: 22.sp,
                                        color: const Color(0xFF283C30),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),

                          // 7-day calendar strip
                          Row(
                            children: List.generate(7, (index) {
                              final day = viewModel.weekDays[index];
                              final isSelected = viewModel.isSameDay(
                                day,
                                viewModel.selectedDate,
                              );
                              final hasDot = viewModel.hasDotForDate(day);

                              return Expanded(
                                child: Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 2.5.w),
                                  child: GestureDetector(
                                    onTap: () => viewModel.selectDate(day),
                                    child: Column(
                                      children: [
                                        Text(
                                          _dayLetters[index],
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF7B837E),
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 180),
                                          width: double.infinity,
                                          height: 46.h,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? const Color(0xFF395644)
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                            border: Border.all(
                                              color: isSelected
                                                  ? const Color(0xFF395644)
                                                  : const Color(0xFFE9EEE7),
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                day.day.toString(),
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 4.h),
                                              Container(
                                                width: 4.5.w,
                                                height: 4.5.w,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: hasDot
                                                      ? (isSelected
                                                          ? Colors.white
                                                          : const Color(
                                                              0xFF395644))
                                                      : Colors.transparent,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          SizedBox(height: 16.h),

                          // Upcoming / Completed / Cancelled tabs
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF2E8),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              children: [
                                _SessionTabPill(
                                  label: 'Upcoming',
                                  isSelected: viewModel.selectedTab ==
                                      YogaSessionTab.upcoming,
                                  onTap: () => viewModel
                                      .setTab(YogaSessionTab.upcoming),
                                ),
                                _SessionTabPill(
                                  label: 'Completed',
                                  isSelected: viewModel.selectedTab ==
                                      YogaSessionTab.completed,
                                  onTap: () => viewModel
                                      .setTab(YogaSessionTab.completed),
                                ),
                                _SessionTabPill(
                                  label: 'Cancelled',
                                  isSelected: viewModel.selectedTab ==
                                      YogaSessionTab.cancelled,
                                  onTap: () => viewModel
                                      .setTab(YogaSessionTab.cancelled),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 18.h),

                          // Selected date title
                          Text(
                            viewModel.selectedDateHeading,
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          SizedBox(height: 12.h),

                          if (viewModel.isLoading)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 48.h),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF395644),
                                  strokeWidth: 2.5,
                                ),
                              ),
                            )
                          else if (viewModel.errorMessage != null &&
                              sessions.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 26.h,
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
                                    size: 28.sp,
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
                                    onPressed: () => viewModel.fetchSessions(),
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
                          else if (sessions.isEmpty)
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
                                    Icons.event_note_outlined,
                                    size: 28.sp,
                                    color: const Color(0xFF8C9790),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'No sessions for this day.',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: const Color(0xFF6B736E),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: sessions.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 12.h),
                              itemBuilder: (_, index) {
                                final item = sessions[index];
                                final isCancelled =
                                    item.tabStatus == YogaSessionTab.cancelled;
                                final hasReason = isCancelled &&
                                    item.cancellationReason.isNotEmpty;

                                return GestureDetector(
                                  onTap: () async {
                                    if (item.tabStatus ==
                                        YogaSessionTab.completed) {
                                      await Navigator.pushNamed(
                                        context,
                                        YogaCompletedSessionScreen.routeName,
                                        arguments: YogaCompletedSessionParams(
                                          id: item.id,
                                          title: item.title,
                                          bookedCount: item.bookedCount,
                                          attendedCount: item.bookedCount,
                                        ),
                                      );
                                      return;
                                    }
                                    await Navigator.pushNamed(
                                      context,
                                      YogaSessionDetailsScreen.routeName,
                                      arguments: YogaSessionDetailsParams(
                                        id: item.id,
                                        title: item.title,
                                        timeRange: item.timeRange,
                                        format: item.sessionFormat,
                                        bookedCount: item.bookedCount,
                                        capacity: item.capacity,
                                      ),
                                    );
                                    if (mounted) {
                                      viewModel.fetchSessions(
                                        showLoader: false,
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(12.w),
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
                                            _SessionThumb(
                                              thumbnailUrl: item.thumbnailUrl,
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.title,
                                                    style: TextStyle(
                                                      fontSize: 14.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                          0xFF1E2421),
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    item.timeRange,
                                                    style: TextStyle(
                                                      fontSize: 11.sp,
                                                      color: const Color(
                                                          0xFF7B837E),
                                                    ),
                                                  ),
                                                  SizedBox(height: 3.h),
                                                  Text(
                                                    item.statusMetaLabel,
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                          0xFF284233),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 5.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isCancelled
                                                    ? const Color(0xFFECEFEA)
                                                    : const Color(0xFFECF2E7),
                                                borderRadius:
                                                    BorderRadius.circular(14.r),
                                              ),
                                              child: Text(
                                                item.badgeLabel,
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: isCancelled
                                                      ? const Color(0xFF5A655E)
                                                      : const Color(0xFF284233),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (hasReason) ...[
                                          SizedBox(height: 12.h),
                                          const Divider(
                                            height: 1,
                                            color: Color(0xFFEEF2EC),
                                          ),
                                          SizedBox(height: 10.h),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding:
                                                    EdgeInsets.only(top: 1.h),
                                                child: Icon(
                                                  Icons.event_busy_outlined,
                                                  size: 16.sp,
                                                  color:
                                                      const Color(0xFF5C6B61),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Cancellation reason',
                                                      style: TextStyle(
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF1E2421),
                                                      ),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      item.cancellationReason,
                                                      style: TextStyle(
                                                        fontSize: 11.5.sp,
                                                        color: const Color(
                                                            0xFF6B736E),
                                                        height: 1.4,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Floating Create session CTA above bottom nav bar
                  Positioned(
                    left: 20.w,
                    right: 20.w,
                    bottom: 92.h,
                    child: SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: _openCreateSession,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF395644),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded, size: 20.sp),
                            SizedBox(width: 8.w),
                            Text(
                              'Create session',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SessionThumb extends StatelessWidget {
  final String? thumbnailUrl;

  const _SessionThumb({this.thumbnailUrl});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 58.w,
      height: 58.w,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3EB),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(
        Icons.self_improvement_rounded,
        size: 28.sp,
        color: const Color(0xFF395644),
      ),
    );

    if (thumbnailUrl == null || thumbnailUrl!.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: CachedNetworkImage(
        imageUrl: thumbnailUrl!,
        width: 58.w,
        height: 58.w,
        fit: BoxFit.cover,
        placeholder: (_, __) => placeholder,
        errorWidget: (_, __, ___) => placeholder,
      ),
    );
  }
}

class _SessionTabPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SessionTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 36.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? const Color(0xFF1E2421)
                  : const Color(0xFF6B736E),
            ),
          ),
        ),
      ),
    );
  }
}
