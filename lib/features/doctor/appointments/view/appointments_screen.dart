import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view/appointment_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/consultation_settings_screen.dart';
import 'package:zemyora_doctor/features/doctor/schedule/view/daily_schedule_screen.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class AppointmentsScreen extends StatefulWidget {
  final bool isActive;

  const AppointmentsScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppointmentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AppointmentsViewModel();
    if (widget.isActive) {
      _viewModel.fetchSchedule();
    }
  }

  @override
  void didUpdateWidget(covariant AppointmentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _viewModel.fetchSchedule();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showMonthCalendarSheet(BuildContext context) {
    DateTime tempSelected = _viewModel.selectedDate;
    DateTime displayedMonth = DateTime(tempSelected.year, tempSelected.month);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final daysInMonth = DateUtils.getDaysInMonth(
              displayedMonth.year,
              displayedMonth.month,
            );
            final firstWeekday =
                DateTime(displayedMonth.year, displayedMonth.month, 1).weekday;
            // Monday = 1 -> 0 leading blanks
            final leadingBlanks = firstWeekday - 1;
            final totalCells = leadingBlanks + daysInMonth;
            final rowCount = (totalCells / 7).ceil();

            const weekdayHeaders = [
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun',
            ];

            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6DCD3),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // Select date + close
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select date',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                            letterSpacing: -0.3,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(sheetCtx),
                          child: Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFE5EAE4),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18.sp,
                              color: const Color(0xFF283C30),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // Month + arrows
                    Row(
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(displayedMonth),
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setSheetState(() {
                            displayedMonth = DateTime(
                              displayedMonth.year,
                              displayedMonth.month - 1,
                            );
                          }),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              size: 22.sp,
                              color: const Color(0xFF283C30),
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        GestureDetector(
                          onTap: () => setSheetState(() {
                            displayedMonth = DateTime(
                              displayedMonth.year,
                              displayedMonth.month + 1,
                            );
                          }),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 22.sp,
                              color: const Color(0xFF283C30),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // Weekday headers
                    Row(
                      children: weekdayHeaders
                          .map(
                            (d) => Expanded(
                              child: Text(
                                d,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    SizedBox(height: 10.h),

                    // Calendar grid
                    Column(
                      children: List.generate(rowCount, (row) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 6.h),
                          child: Row(
                            children: List.generate(7, (col) {
                              final cellIndex = row * 7 + col;
                              final dayNumber = cellIndex - leadingBlanks + 1;
                              if (dayNumber < 1 || dayNumber > daysInMonth) {
                                return const Expanded(child: SizedBox());
                              }
                              final cellDate = DateTime(
                                displayedMonth.year,
                                displayedMonth.month,
                                dayNumber,
                              );
                              final isSelected =
                                  _viewModel.isSameDay(cellDate, tempSelected);
                              final hasNew =
                                  _viewModel.hasNewBookingOnDate(cellDate);
                              final hasBooked =
                                  _viewModel.hasBookedOnDate(cellDate);

                              Color? dotColor;
                              if (hasNew) {
                                dotColor = const Color(0xFFC48E4B);
                              } else if (hasBooked) {
                                dotColor = isSelected
                                    ? Colors.white
                                    : const Color(0xFF567B61);
                              }

                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setSheetState(() {
                                    tempSelected = cellDate;
                                  }),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    width: double.infinity,
                                    margin:
                                        EdgeInsets.symmetric(horizontal: 3.w),
                                    height: 44.h,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF395644)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF395644)
                                            : const Color(0xFFECEFE9),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '$dayNumber',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xFF1E2421),
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Container(
                                          width: 5.w,
                                          height: 5.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                dotColor ?? Colors.transparent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 8.h),

                    // Legend row
                    Row(
                      children: [
                        Container(
                          width: 7.w,
                          height: 7.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFF567B61),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Booked',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Container(
                          width: 7.w,
                          height: 7.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFC48E4B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'New booking',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 18.h),

                    // View appointments CTA
                    ZemyoraPrimaryButton(
                      text:
                          'View appointments • ${DateFormat('d MMM').format(tempSelected)}',
                      onPressed: () {
                        _viewModel.selectDate(tempSelected);
                        Navigator.pop(sheetCtx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<AppointmentsViewModel>(
        builder: (context, viewModel, _) {
          final appointments = viewModel.filteredAppointments;
          final countLabel = appointments.length == 1
              ? '1 appointment'
              : '${appointments.length} appointments';

          return RefreshIndicator(
            color: const Color(0xFF395644),
            onRefresh: viewModel.fetchSchedule,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 108.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // Top Header Row: Schedule + selected date + calendar button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Schedule',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            viewModel.formattedSelectedDate,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        DailyScheduleScreen.routeName,
                      ),
                      child: Container(
                        width: 42.w,
                        height: 42.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: const Color(0xFFE5EAE4),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.025),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.calendar_today_outlined,
                          size: 19.sp,
                          color: const Color(0xFF283C30),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Weekly Calendar Strip Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 14.h),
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
                  child: Column(
                    children: [
                      // Month header + calendar jump + prev/next week arrows
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _showMonthCalendarSheet(context),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  viewModel.monthYearLabel,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15.sp,
                                  color: const Color(0xFF395644),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: viewModel.previousWeek,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              child: Icon(
                                Icons.chevron_left_rounded,
                                size: 22.sp,
                                color: const Color(0xFF283C30),
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          GestureDetector(
                            onTap: viewModel.nextWeek,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              child: Icon(
                                Icons.chevron_right_rounded,
                                size: 22.sp,
                                color: const Color(0xFF283C30),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),

                      // 7-day strip
                      Row(
                        children: List.generate(7, (index) {
                          final date = viewModel.weekDates[index];
                          final isSelected =
                              viewModel.isSameDay(date, viewModel.selectedDate);
                          final hasNew = viewModel.hasNewBookingOnDate(date);
                          final hasBooked = viewModel.hasBookedOnDate(date);

                          Color? dotColor;
                          if (hasNew) {
                            dotColor = const Color(0xFFC48E4B);
                          } else if (hasBooked) {
                            dotColor = isSelected
                                ? Colors.white
                                : const Color(0xFF567B61);
                          }

                          return Expanded(
                            child: GestureDetector(
                              onTap: () => viewModel.selectDate(date),
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                children: [
                                  Text(
                                    AppointmentsViewModel
                                        .weekdayInitials[index],
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF6B736E),
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    width: double.infinity,
                                    margin: EdgeInsets.symmetric(horizontal: 3.w),
                                    height: 48.h,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF395644)
                                          : const Color(0xFFF1F3EC),
                                      borderRadius: BorderRadius.circular(11.r),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          date.day.toString(),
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
                                          width: 5.w,
                                          height: 5.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                dotColor ?? Colors.transparent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                // Legend & Timezone row
                Row(
                  children: [
                    Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFF567B61),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'Booked',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: const Color(0xFF6B736E),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC48E4B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'New booking',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: const Color(0xFF6B736E),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      viewModel.timezoneLabel,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: const Color(0xFF7B837E),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),

                // 3-tab segmented bar: Upcoming X | New Y | Completed Z
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF2E8),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    children: [
                      _FilterTab(
                        label: 'Upcoming ${viewModel.upcomingCount}',
                        isSelected: viewModel.selectedFilter ==
                            ScheduleTabFilter.upcoming,
                        onTap: () =>
                            viewModel.setFilter(ScheduleTabFilter.upcoming),
                      ),
                      _FilterTab(
                        label: 'New ${viewModel.newCount}',
                        isSelected: viewModel.selectedFilter ==
                            ScheduleTabFilter.newBooking,
                        onTap: () =>
                            viewModel.setFilter(ScheduleTabFilter.newBooking),
                      ),
                      _FilterTab(
                        label: 'Completed ${viewModel.completedCount}',
                        isSelected: viewModel.selectedFilter ==
                            ScheduleTabFilter.completed,
                        onTap: () =>
                            viewModel.setFilter(ScheduleTabFilter.completed),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Day appointments / New bookings header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      viewModel.sectionTitle,
                      style: TextStyle(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    Text(
                      countLabel,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: const Color(0xFF7B837E),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // Loading / Error / Appointments List or Empty state
                if (viewModel.isLoading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 36.h),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF395644),
                      ),
                    ),
                  )
                else if (viewModel.errorMessage != null && appointments.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 28.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: const Color(0xFFE5EAE4),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          viewModel.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF8C2B2B),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        TextButton(
                          onPressed: viewModel.fetchSchedule,
                          child: Text(
                            'Retry',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF395644),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (appointments.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 32.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: const Color(0xFFE5EAE4),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_available_outlined,
                          size: 30.sp,
                          color: const Color(0xFF8C968F),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'No appointments for this filter',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4F5A53),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: appointments.length,
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (_, index) {
                      final item = appointments[index];
                      return _ScheduleAppointmentCard(
                        item: item,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppointmentDetailsScreen.routeName,
                          arguments: item,
                        ),
                      );
                    },
                  ),
                SizedBox(height: 18.h),

                // Manage availability pill button
                GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    ConsultationSettingsScreen.routeName,
                  ),
                  child: Container(
                    width: double.infinity,
                    height: 48.h,
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: const Color(0xFFE5EAE4),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.025),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Icons.calendar_today_outlined,
                            size: 18.sp,
                            color: const Color(0xFF283C30),
                          ),
                        ),
                        Text(
                          'Manage availability',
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
          );
        },
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTab({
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
              fontSize: 11.5.sp,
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

class _ScheduleAppointmentCard extends StatelessWidget {
  final AppointmentItem item;
  final VoidCallback onTap;

  const _ScheduleAppointmentCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isInternational = item.visitType.toLowerCase() == 'international';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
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
            // Avatar or Initials tile
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: const Color(0xFFDFECDB),
                borderRadius: BorderRadius.circular(13.r),
              ),
              alignment: Alignment.center,
              child: item.showInitialsOnly
                  ? Text(
                      item.initials,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF284233),
                      ),
                    )
                  : Icon(
                      Icons.person_rounded,
                      size: 28.sp,
                      color: const Color(0xFF395644),
                    ),
            ),
            SizedBox(width: 12.w),

            // Details column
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
                  SizedBox(height: 2.h),
                  Text(
                    item.scheduleTimeAndMode,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF6B736E),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.visitType,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight:
                          isInternational ? FontWeight.w600 : FontWeight.w400,
                      color: isInternational
                          ? const Color(0xFF9B6422)
                          : const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),

            // Right contextual column
            if (item.isUpNext)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCEAD6),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Up next',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF284233),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'View details ›',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF284233),
                    ),
                  ),
                ],
              )
            else if (item.isNewBooking)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8EAD3),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'New',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF8C561B),
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19.sp,
                    color: const Color(0xFF5D6660),
                  ),
                ],
              )
            else if (item.checkEligibility)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19.sp,
                    color: const Color(0xFF5D6660),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Check eligibility',
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF9B6422),
                    ),
                  ),
                ],
              )
            else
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
