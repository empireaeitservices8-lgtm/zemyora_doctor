import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/home/view_model/wellness_home_view_model.dart';
import 'package:zemyora_doctor/features/wellness/notifications/view/wellness_notifications_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_plan_requests_screen.dart';
import 'package:zemyora_doctor/features/wellness/progress/view/wellness_review_progress_screen.dart';
import 'package:zemyora_doctor/features/wellness/progress/view_model/wellness_review_progress_view_model.dart';

class WellnessHomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const WellnessHomeScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<WellnessHomeScreen> createState() => _WellnessHomeScreenState();
}

class _WellnessHomeScreenState extends State<WellnessHomeScreen> {
  late final WellnessHomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessHomeViewModel();
    _viewModel.fetchHome();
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
        child: SafeArea(
          bottom: false,
          child: Consumer<WellnessHomeViewModel>(
            builder: (context, viewModel, _) {
              final ready = viewModel.checkinReadyToReview;
              final photoUrl = viewModel.profilePhotoUrl;

              return RefreshIndicator(
                color: const Color(0xFF395644),
                onRefresh: () => viewModel.fetchHome(silent: true),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 110.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row: Coach avatar + Greeting + Notification bell
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 23.r,
                            backgroundColor: const Color(0xFFDFECDB),
                            backgroundImage: photoUrl != null
                                ? NetworkImage(photoUrl)
                                : null,
                            child: photoUrl == null
                                ? Icon(
                                    Icons.eco_outlined,
                                    size: 22.sp,
                                    color: const Color(0xFF395644),
                                  )
                                : null,
                          ),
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
                                  viewModel.coachName,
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
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              WellnessNotificationsScreen.routeName,
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 42.w,
                                  height: 42.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.notifications_none_rounded,
                                    size: 21.sp,
                                    color: const Color(0xFF283C30),
                                  ),
                                ),
                                if (viewModel.hasUnreadNotifications)
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: Container(
                                      width: 9.w,
                                      height: 9.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFB58E4E),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // This week's check-ins header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "This week's check-ins",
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

                      // Weekly summary card (static structure, API data)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(
                            color: const Color(0xFFE5EAE4),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (viewModel.weekDateRange.isNotEmpty) ...[
                              Text(
                                viewModel.weekDateRange,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFF7B837E),
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _WeekMetricCol(
                                      count: viewModel.totalCheckIns
                                          .toString()
                                          .padLeft(2, '0'),
                                      label: 'Total',
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: 24.w,
                                    thickness: 1,
                                    color: const Color(0xFFE8EDE6),
                                  ),
                                  Expanded(
                                    child: _WeekMetricCol(
                                      count: viewModel.pendingCheckIns
                                          .toString()
                                          .padLeft(2, '0'),
                                      label: 'Pending',
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: 24.w,
                                    thickness: 1,
                                    color: const Color(0xFFE8EDE6),
                                  ),
                                  Expanded(
                                    child: _WeekMetricCol(
                                      count: viewModel.reviewedCheckIns
                                          .toString()
                                          .padLeft(2, '0'),
                                      label: 'Reviewed',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Check-in ready to review (static heading, API data)
                      Text(
                        'Check-in ready to review',
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      if (ready != null)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF234031),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'CLIENT UPDATE',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFC8D7C8),
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  Text(
                                    viewModel
                                        .formatSubmittedLabel(ready.submittedAt),
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFDCE7D5),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Container(
                                    width: 62.w,
                                    height: 62.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3A5B49),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      size: 30.sp,
                                      color: const Color(0xFFDCE7D5),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ready.clientName,
                                          style: TextStyle(
                                            fontSize: 17.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          ready.planName,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: const Color(0xFFC8D7C8),
                                          ),
                                        ),
                                        SizedBox(height: 7.h),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10.w,
                                            vertical: 4.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(14.r),
                                          ),
                                          child: Text(
                                            ready.statusLabel.isNotEmpty
                                                ? ready.statusLabel
                                                : 'Progress submitted',
                                            style: TextStyle(
                                              fontSize: 10.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E3227),
                                            ),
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
                                  onPressed: () async {
                                    final reviewed = await Navigator.pushNamed(
                                      context,
                                      WellnessReviewProgressScreen.routeName,
                                      arguments: WellnessReviewProgressParams(
                                        id: ready.id,
                                        clientName: ready.clientName,
                                        programmeName: ready.planName,
                                        submittedDateLabel: viewModel
                                            .formatSubmittedLabel(
                                                ready.submittedAt),
                                        checkin: ready,
                                      ),
                                    );
                                    if (reviewed == true && mounted) {
                                      viewModel.fetchHome(silent: true);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDCE7D5),
                                    foregroundColor: const Color(0xFF1E3227),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22.r),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.description_outlined,
                                          size: 17.sp),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Review progress',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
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
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 20.sp,
                                  color: const Color(0xFF395644),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  viewModel.isLoading
                                      ? 'Loading check-ins...'
                                      : 'No check-ins waiting for review.',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: const Color(0xFF6B736E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 20.h),

                      // Quick actions (always static 4 tiles)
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
                            child: _WellnessQuickActionTile(
                              icon: Icons.description_outlined,
                              label: 'Plan requests',
                              onTap: () => Navigator.pushNamed(
                                context,
                                WellnessPlanRequestsScreen.routeName,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: _WellnessQuickActionTile(
                              icon: Icons.people_outline_rounded,
                              label: 'Clients',
                              onTap: () => widget.onSwitchTab?.call(2),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: _WellnessQuickActionTile(
                              icon: Icons.eco_outlined,
                              label: 'Plans',
                              onTap: () => widget.onSwitchTab?.call(2),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: _WellnessQuickActionTile(
                              icon: Icons.calendar_today_outlined,
                              label: 'Schedule',
                              onTap: () => widget.onSwitchTab?.call(1),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Upcoming check-ins (static heading, API list)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Upcoming check-ins',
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
                      if (viewModel.upcomingCheckIns.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            viewModel.isLoading
                                ? 'Loading upcoming check-ins...'
                                : 'No upcoming check-ins scheduled.',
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
                          itemCount: viewModel.upcomingCheckIns.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (_, index) {
                            final item = viewModel.upcomingCheckIns[index];
                            return Container(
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
                                  Container(
                                    width: 46.w,
                                    height: 46.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF3EB),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      size: 22.sp,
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
                                          item.clientName,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.planName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: const Color(0xFF7B837E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDFECDB),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Text(
                                      viewModel.formatDueBadge(item.dueDate),
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF284233),
                                      ),
                                    ),
                                  ),
                                ],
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

class _WeekMetricCol extends StatelessWidget {
  final String count;
  final String label;

  const _WeekMetricCol({
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5.sp,
            color: const Color(0xFF7B837E),
          ),
        ),
      ],
    );
  }
}

class _WellnessQuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _WellnessQuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
        ),
        child: Column(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: const Color(0xFFECF2E7),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 18.sp, color: const Color(0xFF284233)),
            ),
            SizedBox(height: 7.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E2421),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
