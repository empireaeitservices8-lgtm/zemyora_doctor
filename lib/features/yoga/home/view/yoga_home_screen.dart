import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/home/view_model/yoga_home_view_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/create_yoga_session_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_session_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_session_details_view_model.dart';

class YogaHomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const YogaHomeScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<YogaHomeScreen> createState() => _YogaHomeScreenState();
}

class _YogaHomeScreenState extends State<YogaHomeScreen> {
  late final YogaHomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaHomeViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchHome();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildAvatar(String? url) {
    final hasUrl = url != null && url.trim().isNotEmpty;
    return ClipOval(
      child: Container(
        width: 46.w,
        height: 46.w,
        color: const Color(0xFFDFECDB),
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Icon(
                  Icons.self_improvement_rounded,
                  size: 24.sp,
                  color: const Color(0xFF395644),
                ),
              )
            : Icon(
                Icons.self_improvement_rounded,
                size: 24.sp,
                color: const Color(0xFF395644),
              ),
      ),
    );
  }

  Widget _buildThumbnail(
    String? url, {
    required double size,
    required Color bgColor,
    required Color iconColor,
  }) {
    final hasUrl = url != null && url.trim().isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: size,
        height: size,
        color: bgColor,
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Icon(
                  Icons.self_improvement_rounded,
                  size: size * 0.48,
                  color: iconColor,
                ),
              )
            : Icon(
                Icons.self_improvement_rounded,
                size: size * 0.48,
                color: iconColor,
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
        child: SafeArea(
          bottom: false,
          child: Consumer<YogaHomeViewModel>(
            builder: (context, viewModel, _) {
              final next = viewModel.nextSession;
              return RefreshIndicator(
                color: const Color(0xFF395644),
                onRefresh: viewModel.fetchHome,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 110.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Instructor header
                      Row(
                        children: [
                          _buildAvatar(viewModel.profilePhotoUrl),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  viewModel.greeting,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: const Color(0xFF6B736E),
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  viewModel.instructorName.isNotEmpty
                                      ? viewModel.instructorName
                                      : 'Instructor',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Today's classes header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's classes",
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => widget.onSwitchTab?.call(1),
                            child: Text(
                              'View schedule ›',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF284233),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),

                      // 3 stat cards
                      Row(
                        children: [
                          Expanded(
                            child: _TodayStatCard(
                              count: viewModel.upcomingCount
                                  .toString()
                                  .padLeft(2, '0'),
                              label: 'Upcoming',
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _TodayStatCard(
                              count: viewModel.bookingsCount
                                  .toString()
                                  .padLeft(2, '0'),
                              label: 'Bookings',
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _TodayStatCard(
                              count: viewModel.completedCount
                                  .toString()
                                  .padLeft(2, '0'),
                              label: 'Completed',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Next live session
                      Text(
                        'Next live session',
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 10.h),

                      if (next != null)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF284636),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildThumbnail(
                                    next.thumbnailUrl,
                                    size: 74.w,
                                    bgColor: const Color(0xFF3A5B49),
                                    iconColor: const Color(0xFFDCE7D5),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (next.formattedStartTime.isNotEmpty)
                                          Text(
                                            next.formattedStartTime,
                                            style: TextStyle(
                                              fontSize: 10.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFFD4E0D4),
                                            ),
                                          ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          next.title,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        if (next.metaLine.isNotEmpty) ...[
                                          SizedBox(height: 3.h),
                                          Text(
                                            next.metaLine,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFFC8D7C8),
                                            ),
                                          ),
                                        ],
                                        SizedBox(height: 4.h),
                                        Text(
                                          next.bookedFraction,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 14.h),
                              SizedBox(
                                width: double.infinity,
                                height: 44.h,
                                child: ElevatedButton(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    YogaSessionDetailsScreen.routeName,
                                    arguments: YogaSessionDetailsParams(
                                      id: next.id,
                                      title: next.title,
                                      dateShort: next.dateShort,
                                      dateFull: next.dateFull,
                                      timeRange: next.formattedTimeRange,
                                      level: next.level,
                                      format: next.sessionFormat,
                                      bookedCount: next.bookedCount,
                                      capacity: next.capacity,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDCE7D5),
                                    foregroundColor: const Color(0xFF1E3227),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22.r),
                                    ),
                                  ),
                                  child: Text(
                                    'View session',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (viewModel.isLoading &&
                          viewModel.dashboard == null)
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
                              width: 1,
                            ),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Color(0xFF395644),
                                strokeWidth: 2.2,
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 22.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'No upcoming live session scheduled.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        ),
                      SizedBox(height: 20.h),

                      // Quick actions
                      Text(
                        'Quick actions',
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.add_rounded,
                              label: 'Create session',
                              onTap: () async {
                                final created = await Navigator.pushNamed(
                                  context,
                                  CreateYogaSessionScreen.routeName,
                                );
                                if (created == true && mounted) {
                                  viewModel.fetchHome();
                                }
                              },
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.calendar_today_outlined,
                              label: 'My sessions',
                              onTap: () => widget.onSwitchTab?.call(1),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.menu_book_outlined,
                              label: 'Recordings',
                              onTap: () => widget.onSwitchTab?.call(2),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Upcoming today
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Upcoming today',
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => widget.onSwitchTab?.call(1),
                            child: Text(
                              'View all ›',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF284233),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),

                      if (viewModel.isLoading && viewModel.dashboard == null)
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
                              width: 1,
                            ),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Color(0xFF395644),
                                strokeWidth: 2.2,
                              ),
                            ),
                          ),
                        )
                      else if (viewModel.upcomingToday.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 22.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'No sessions scheduled for today.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: viewModel.upcomingToday.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (_, index) {
                            final item = viewModel.upcomingToday[index];
                            return GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                context,
                                YogaSessionDetailsScreen.routeName,
                                arguments: YogaSessionDetailsParams(
                                  id: item.id,
                                  title: item.title,
                                  dateShort: item.dateShort,
                                  dateFull: item.dateFull,
                                  timeRange: item.formattedTimeRange,
                                  level: item.level,
                                  format: item.sessionFormat,
                                  bookedCount: item.bookedCount,
                                  capacity: item.capacity,
                                ),
                              ),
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
                                child: Row(
                                  children: [
                                    _buildThumbnail(
                                      item.thumbnailUrl,
                                      size: 54.w,
                                      bgColor: const Color(0xFFEEF3EB),
                                      iconColor: const Color(0xFF395644),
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
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          if (item.formattedTimeRange
                                              .isNotEmpty) ...[
                                            SizedBox(height: 2.h),
                                            Text(
                                              item.formattedTimeRange,
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                color: const Color(0xFF7B837E),
                                              ),
                                            ),
                                          ],
                                          SizedBox(height: 2.h),
                                          Text(
                                            item.learnersBookedLabel,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF284233),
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
                                        color: const Color(0xFFECF2E7),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                      ),
                                      child: Text(
                                        item.sessionFormat,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF284233),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TodayStatCard extends StatelessWidget {
  final String count;
  final String label;

  const _TodayStatCard({
    required this.count,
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
            count,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF284233),
              height: 1.1,
            ),
          ),
          SizedBox(height: 6.h),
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

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
        ),
        child: Column(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: const BoxDecoration(
                color: Color(0xFFEEF3EB),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 19.sp,
                color: const Color(0xFF395644),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E2421),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
