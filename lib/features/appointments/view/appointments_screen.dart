import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/appointments/view/appointment_details_screen.dart';
import 'package:zemyora_doctor/features/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/schedule/view/daily_schedule_screen.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppointmentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AppointmentsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openItem(BuildContext context, AppointmentItem item) {
    if (item.status == AppointmentStatus.cancelled) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cancellation reason',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  '${item.patientName} • ${item.timeLabel}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF7B837E),
                  ),
                ),
                SizedBox(height: 14.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F3F3),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    item.cancellationReason ?? 'No reason provided.',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFF4A2A2A),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppointmentDetailsScreen.routeName,
      arguments: item,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<AppointmentsViewModel>(
        builder: (context, viewModel, _) {
          final appointments = viewModel.filteredAppointments;

          return Padding(
            padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 96.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appointments',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Your consultation queue',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B736E),
                  ),
                ),
                SizedBox(height: 16.h),

                // Segmented tab bar
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF2E8),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    children: [
                      _SegmentedTabItem(
                        label: 'Upcoming',
                        isSelected: viewModel.selectedTab ==
                            AppointmentStatus.upcoming,
                        onTap: () =>
                            viewModel.setTab(AppointmentStatus.upcoming),
                      ),
                      _SegmentedTabItem(
                        label: 'Completed',
                        isSelected: viewModel.selectedTab ==
                            AppointmentStatus.completed,
                        onTap: () =>
                            viewModel.setTab(AppointmentStatus.completed),
                      ),
                      _SegmentedTabItem(
                        label: 'Cancelled',
                        isSelected: viewModel.selectedTab ==
                            AppointmentStatus.cancelled,
                        onTap: () =>
                            viewModel.setTab(AppointmentStatus.cancelled),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Queue cards list
                Expanded(
                  child: appointments.isEmpty
                      ? Center(
                          child: Text(
                            'No appointments found',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              color: const Color(0xFF7B837E),
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: appointments.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final item = appointments[index];
                            return _AppointmentQueueCard(
                              item: item,
                              onTap: () => _openItem(context, item),
                            );
                          },
                        ),
                ),
                SizedBox(height: 12.h),

                // View daily schedule CTA button
                ZemyoraPrimaryButton(
                  text: 'View daily schedule',
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      DailyScheduleScreen.routeName,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SegmentedTabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentedTabItem({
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
          height: 38.h,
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
              fontSize: 12.5.sp,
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

class _AppointmentQueueCard extends StatelessWidget {
  final AppointmentItem item;
  final VoidCallback onTap;

  const _AppointmentQueueCard({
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
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                color: const Color(0xFFDFECDB),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: item.showInitialsOnly
                  ? Text(
                      item.initials,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF284233),
                      ),
                    )
                  : Icon(
                      Icons.person_rounded,
                      size: 25.sp,
                      color: const Color(0xFF395644),
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.patientName,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    item.queueSubtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF707873),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 19.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}
