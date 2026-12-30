import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view/appointment_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view/waiting_room_screen.dart';
import 'package:zemyora_doctor/features/doctor/home/view_model/home_view_model.dart';
import 'package:zemyora_doctor/features/doctor/notifications/view/notifications_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/consultation_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const HomeScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openAvailabilitySettings(BuildContext context) {
    Navigator.pushNamed(context, ConsultationSettingsScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<HomeViewModel>(
        builder: (context, viewModel, _) {
          final progressRatio = viewModel.totalAppointmentsToday > 0
              ? viewModel.completedAppointments /
                  viewModel.totalAppointmentsToday
              : 0.0;

          return RefreshIndicator(
            color: const Color(0xFF395644),
            onRefresh: viewModel.fetchDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 108.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (viewModel.isLoading && !viewModel.hasDashboardData)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: const LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: Color(0xFFDCE5D8),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF395644),
                          ),
                        ),
                      ),
                    ),
                  if (viewModel.errorMessage != null &&
                      !viewModel.hasDashboardData)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 14.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9E4E4),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              viewModel.errorMessage!,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: const Color(0xFF8C2B2B),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: viewModel.fetchDashboard,
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF395644),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Top Header Row
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => widget.onSwitchTab?.call(3),
                        child: Container(
                          width: 46.w,
                          height: 46.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: viewModel.doctorPhotoUrl != null
                                ? Image.network(
                                    viewModel.doctorPhotoUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Image.asset(
                                      'assets/images/doctor_workspace.jpg',
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Image.asset(
                                    'assets/images/doctor_workspace.jpg',
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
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
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            viewModel.doctorName,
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
                        NotificationsScreen.routeName,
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
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.notifications_none_rounded,
                              size: 21.sp,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          if (viewModel.unreadNotificationsCount > 0)
                            Positioned(
                              right: 8.w,
                              top: 8.h,
                              child: Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFB58E4E),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Accepting Instant Calls Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 13.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: const Color(0xFFE5EAE4),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: viewModel.isAcceptingInstantCalls
                              ? const Color(0xFF395644)
                              : const Color(0xFFA0A8A3),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Accepting instant calls',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              viewModel.isAcceptingInstantCalls
                                  ? 'Available now • ${viewModel.timezoneLabel}'
                                  : 'Offline • ${viewModel.timezoneLabel}',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF7B837E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _InstantCallSwitch(
                        value: viewModel.isAcceptingInstantCalls,
                        onChanged: viewModel.toggleInstantCalls,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // Today's Appointments Header
                _SectionHeader(
                  title: "Today's appointments",
                  actionText: 'Daily schedule ›',
                  onActionTap: () => widget.onSwitchTab?.call(1),
                ),
                SizedBox(height: 10.h),

                // Today's Appointments Summary Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F6EE),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFFE2EADB),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  viewModel.dateLabel,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF6B736E),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      viewModel.totalAppointmentsToday
                                          .toString()
                                          .padLeft(2, '0'),
                                      style: TextStyle(
                                        fontSize: 34.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF284233),
                                        height: 1.0,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Booked',
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                        Text(
                                          'appointments',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFF6B736E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12.w),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: Image.asset(
                              'assets/images/splash_herbs.jpg',
                              width: 112.w,
                              height: 76.h,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: const Divider(
                          height: 1,
                          color: Color(0xFFE1E8DD),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            viewModel.upcomingAppointments
                                .toString()
                                .padLeft(2, '0'),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF284233),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Upcoming',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                          SizedBox(width: 28.w),
                          Text(
                            viewModel.completedAppointments
                                .toString()
                                .padLeft(2, '0'),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF284233),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: LinearProgressIndicator(
                          value: progressRatio,
                          minHeight: 4.h,
                          backgroundColor: const Color(0xFFDCE5D8),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF395644),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // Next Consultation Section
                Text(
                  'Next consultation',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
                SizedBox(height: 10.h),
                if (viewModel.hasNextConsultation)
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppointmentDetailsScreen.routeName,
                        arguments: viewModel.nextAppointment,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF32503E),
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF32503E).withValues(alpha: 0.22),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'UP NEXT',
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 14.sp,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    viewModel.nextConsultationTime,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),
                          Row(
                            children: [
                              Container(
                                width: 62.w,
                                height: 62.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDFECDB),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 34.sp,
                                  color: const Color(0xFF395644),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      viewModel.nextPatientName,
                                      style: TextStyle(
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      viewModel.nextPatientMeta,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w400,
                                        color:
                                            Colors.white.withValues(alpha: 0.82),
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Row(
                                      children: [
                                        _WhiteTagPill(
                                          label: viewModel.nextConsultationMode,
                                        ),
                                        SizedBox(width: 8.w),
                                        _WhiteTagPill(
                                          label: viewModel
                                              .nextConsultationVisitType,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                WaitingRoomScreen.routeName,
                                arguments: WaitingRoomParams(
                                  patient: viewModel.nextPatient,
                                  appointmentId: viewModel.nextAppointment.id,
                                  isAudioOnly:
                                      viewModel.nextConsultationMode
                                              .toLowerCase() ==
                                          'audio',
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 46.h,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCE8D6),
                                borderRadius: BorderRadius.circular(23.r),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Icon(
                                      Icons.videocam_outlined,
                                      size: 20.sp,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                  Text(
                                    'Join consultation',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 20.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: const Color(0xFFE5EAE4),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'No upcoming consultation scheduled right now.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: const Color(0xFF6B736E),
                      ),
                    ),
                  ),
                SizedBox(height: 20.h),

                // Quick Actions Section
                Text(
                  'Quick actions',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.calendar_today_outlined,
                        label: 'New Appointments',
                        badgeCount: viewModel.bookingRequestsCount,
                        onTap: () => widget.onSwitchTab?.call(1),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.people_outline_rounded,
                        label: 'Patient records',
                        onTap: () => widget.onSwitchTab?.call(2),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.calendar_month_outlined,
                        label: 'Availability',
                        onTap: () => _openAvailabilitySettings(context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Upcoming Today Section
                _SectionHeader(
                  title: 'Upcoming today',
                  actionText: 'View all ›',
                  onActionTap: () => widget.onSwitchTab?.call(1),
                ),
                SizedBox(height: 10.h),
                if (viewModel.upcomingToday.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 18.h,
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
                      'No more upcoming appointments today.',
                      style: TextStyle(
                        fontSize: 12.5.sp,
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
                    itemBuilder: (context, index) {
                      final item = viewModel.upcomingToday[index];
                      return _UpcomingTodayCard(
                        item: item,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppointmentDetailsScreen.routeName,
                            arguments: item.toAppointmentItem(),
                          );
                        },
                      );
                    },
                  ),
                SizedBox(height: 20.h),

                // Follow-up Queue Section
                _SectionHeader(
                  title: 'Follow-up queue',
                  actionText: 'View queue ›',
                  onActionTap: () => widget.onSwitchTab?.call(2),
                ),
                SizedBox(height: 10.h),
                GestureDetector(
                  onTap: () => widget.onSwitchTab?.call(2),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: const Color(0xFFE5EAE4),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.025),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64.w,
                          height: 64.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE8D6),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                viewModel.followUpsTotalThisWeek
                                    .toString()
                                    .padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF284233),
                                  height: 1.0,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Follow-ups',
                                style: TextStyle(
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF284233),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Follow-ups this week',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                viewModel.followUpsBreakdown,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFF707873),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'Manage follow-ups ›',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF284233),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Your Availability Section
                _SectionHeader(
                  title: 'Your availability',
                  actionText: 'Manage ›',
                  onActionTap: () => _openAvailabilitySettings(context),
                ),
                SizedBox(height: 10.h),
                GestureDetector(
                  onTap: () => _openAvailabilitySettings(context),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: const Color(0xFFE5EAE4),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.025),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44.w,
                          height: 44.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF3EB),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.calendar_today_outlined,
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
                                "Today's working hours",
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                viewModel.availabilityHoursLabel,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                viewModel.availabilityModesLabel,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: const Color(0xFF7B837E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20.sp,
                          color: const Color(0xFF5D6660),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionText;
  final VoidCallback onActionTap;

  const _SectionHeader({
    required this.title,
    required this.actionText,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E2421),
          ),
        ),
        GestureDetector(
          onTap: onActionTap,
          child: Text(
            actionText,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF284233),
            ),
          ),
        ),
      ],
    );
  }
}

class _WhiteTagPill extends StatelessWidget {
  final String label;

  const _WhiteTagPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF284233),
        ),
      ),
    );
  }
}

class _InstantCallSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _InstantCallSwitch({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 46.w,
        height: 26.h,
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: value ? const Color(0xFF395644) : const Color(0xFFCFD6D1),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20.w,
            height: 20.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? badgeCount;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFE5EAE4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F0E4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 19.sp,
                    color: const Color(0xFF395644),
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0)
                  Positioned(
                    right: -6.w,
                    top: -4.h,
                    child: Container(
                      width: 20.w,
                      height: 20.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFA9874C),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount.toString(),
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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

class _UpcomingTodayCard extends StatelessWidget {
  final UpcomingTodayItem item;
  final VoidCallback onTap;

  const _UpcomingTodayCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFE5EAE4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: const Color(0xFFDFECDB),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.person_rounded,
                size: 26.sp,
                color: const Color(0xFF395644),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.timeAndMode,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF707873),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.tag,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: item.isInternational
                          ? const Color(0xFFA66B24)
                          : const Color(0xFF284233),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                item.isAudio ? Icons.call_outlined : Icons.videocam_outlined,
                size: 19.sp,
                color: const Color(0xFF395644),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
