import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/notifications/view_model/wellness_notifications_view_model.dart';

class WellnessNotificationsScreen extends StatefulWidget {
  static const routeName = '/WellnessNotificationsScreen';

  const WellnessNotificationsScreen({super.key});

  @override
  State<WellnessNotificationsScreen> createState() =>
      _WellnessNotificationsScreenState();
}

class _WellnessNotificationsScreenState
    extends State<WellnessNotificationsScreen> {
  late final WellnessNotificationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessNotificationsViewModel();
    _viewModel.fetchNotifications();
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
                child: Consumer<WellnessNotificationsViewModel>(
                  builder: (context, viewModel, _) {
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: () =>
                          viewModel.fetchNotifications(silent: true),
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
                                        'Notifications',
                                        style: TextStyle(
                                          fontSize: 21.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Updates on your clients and plans',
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
                            SizedBox(height: 20.h),

                            // Today header + Mark all read
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Today',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: viewModel.markAllRead,
                                  child: Text(
                                    'Mark all read',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: viewModel.hasUnread
                                          ? const Color(0xFF284233)
                                          : const Color(0xFF99A39D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),

                            if (viewModel.todayItems.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                  ),
                                ),
                                child: Text(
                                  viewModel.isLoading
                                      ? 'Loading notifications...'
                                      : 'No notifications today.',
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
                                itemCount: viewModel.todayItems.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 10.h),
                                itemBuilder: (_, index) {
                                  final item = viewModel.todayItems[index];
                                  return _WellnessNotificationCard(
                                    item: item,
                                    onTap: () => viewModel.markRead(item.id),
                                  );
                                },
                              ),
                            SizedBox(height: 20.h),

                            Text(
                              'Earlier',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            SizedBox(height: 10.h),

                            if (viewModel.earlierItems.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                  ),
                                ),
                                child: Text(
                                  viewModel.isLoading
                                      ? 'Loading...'
                                      : 'No earlier notifications.',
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
                                itemCount: viewModel.earlierItems.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 10.h),
                                itemBuilder: (_, index) {
                                  final item = viewModel.earlierItems[index];
                                  return _WellnessNotificationCard(
                                    item: item,
                                    onTap: () => viewModel.markRead(item.id),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _WellnessNotificationCard extends StatelessWidget {
  final WellnessNotificationItem item;
  final VoidCallback onTap;

  const _WellnessNotificationCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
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
                    color: const Color(0xFFE8F0E4),
                    borderRadius: BorderRadius.circular(11.r),
                  ),
                  child: Icon(
                    item.iconData,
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
                        item.title,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        item.subtitle,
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
                SizedBox(width: 6.w),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 19.sp,
                  color: const Color(0xFF5D6660),
                ),
              ],
            ),
          ),
          if (item.isUnread)
            Positioned(
              top: 10.h,
              right: 12.w,
              child: Container(
                width: 7.5.w,
                height: 7.5.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFB58E4E),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
