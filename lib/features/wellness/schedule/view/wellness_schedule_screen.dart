import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/progress/view/wellness_review_progress_screen.dart';
import 'package:zemyora_doctor/features/wellness/progress/view_model/wellness_review_progress_view_model.dart';
import 'package:zemyora_doctor/features/wellness/schedule/view_model/wellness_schedule_view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessScheduleScreen extends StatefulWidget {
  final bool isActive;

  const WellnessScheduleScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<WellnessScheduleScreen> createState() => _WellnessScheduleScreenState();
}

class _WellnessScheduleScreenState extends State<WellnessScheduleScreen> {
  late final WellnessScheduleViewModel _viewModel;

  static const _weekHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessScheduleViewModel();
    _viewModel.fetchSchedule();
  }

  @override
  void didUpdateWidget(covariant WellnessScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchSchedule(silent: true);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Color _dotColor(SchedulePlanDotType type, {required bool isSelected}) {
    switch (type) {
      case SchedulePlanDotType.active:
        return isSelected ? const Color(0xFFDCE7D5) : const Color(0xFF395644);
      case SchedulePlanDotType.due:
        return const Color(0xFFD0943F);
      case SchedulePlanDotType.completed:
        return isSelected ? const Color(0xFFB5C7B6) : const Color(0xFFA0ADA1);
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
          child: Consumer<WellnessScheduleViewModel>(
            builder: (context, viewModel, _) {
              final totalCells =
                  viewModel.leadingEmptySlots + viewModel.daysInMonth;
              final rows = (totalCells / 7).ceil();

              return RefreshIndicator(
                color: const Color(0xFF395644),
                onRefresh: () => viewModel.fetchSchedule(silent: true),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 115.h),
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
                      'Assigned plans & daily habit activity',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF6B736E),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Monthly calendar card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 12.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: const Color(0xFFE5EAE4),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          // Month header + nav buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                viewModel.monthYearLabel,
                                style: TextStyle(
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              Row(
                                children: [
                                  _MonthNavBtn(
                                    icon: Icons.chevron_left_rounded,
                                    onTap: viewModel.previousMonth,
                                  ),
                                  SizedBox(width: 8.w),
                                  _MonthNavBtn(
                                    icon: Icons.chevron_right_rounded,
                                    onTap: viewModel.nextMonth,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),

                          // Weekday headers
                          Row(
                            children: _weekHeaders
                                .map(
                                  (day) => Expanded(
                                    child: Center(
                                      child: Text(
                                        day,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF7B837E),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          SizedBox(height: 8.h),

                          // Month day grid
                          Column(
                            children: List.generate(rows, (rowIndex) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 3.h),
                                child: Row(
                                  children: List.generate(7, (colIndex) {
                                    final cellIndex = rowIndex * 7 + colIndex;
                                    final dayNum = cellIndex -
                                        viewModel.leadingEmptySlots +
                                        1;
                                    if (dayNum < 1 ||
                                        dayNum > viewModel.daysInMonth) {
                                      return const Expanded(
                                          child: SizedBox(height: 40));
                                    }

                                    final date = DateTime(
                                      viewModel.focusedMonth.year,
                                      viewModel.focusedMonth.month,
                                      dayNum,
                                    );
                                    final isSelected = viewModel.isSameDay(
                                      date,
                                      viewModel.selectedDate,
                                    );
                                    final dots = viewModel.dotsForDate(date);

                                    return Expanded(
                                      child: GestureDetector(
                                        onTap: () => viewModel.selectDate(date),
                                        behavior: HitTestBehavior.opaque,
                                        child: Center(
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 160),
                                            width: 38.w,
                                            height: 40.h,
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? const Color(0xFF395644)
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(11.r),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  dayNum.toString(),
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    fontWeight: isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                    color: isSelected
                                                        ? Colors.white
                                                        : const Color(
                                                            0xFF1E2421),
                                                  ),
                                                ),
                                                SizedBox(height: 3.h),
                                                SizedBox(
                                                  height: 5.w,
                                                  child: dots.isEmpty
                                                      ? null
                                                      : Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: dots
                                                              .map(
                                                                (d) =>
                                                                    Container(
                                                                  margin: EdgeInsets
                                                                      .symmetric(
                                                                    horizontal:
                                                                        1.5.w,
                                                                  ),
                                                                  width: 4.5.w,
                                                                  height: 4.5.w,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: _dotColor(
                                                                      d,
                                                                      isSelected:
                                                                          isSelected,
                                                                    ),
                                                                    shape: BoxShape
                                                                        .circle,
                                                                  ),
                                                                ),
                                                              )
                                                              .toList(),
                                                        ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              );
                            }),
                          ),
                          SizedBox(height: 10.h),
                          const Divider(height: 1, color: Color(0xFFEEF2EC)),
                          SizedBox(height: 10.h),

                          // Legend row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: const [
                              _CalendarLegendDot(
                                color: Color(0xFF395644),
                                label: 'Active plan',
                              ),
                              _CalendarLegendDot(
                                color: Color(0xFFD0943F),
                                label: 'Plan due',
                              ),
                              _CalendarLegendDot(
                                color: Color(0xFFA0ADA1),
                                label: 'Completed plan',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),

                    // Selected date heading + Today shortcut
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                viewModel.selectedDateHeading,
                                style: TextStyle(
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                viewModel.daySummarySubtitle,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: viewModel.jumpToToday,
                          child: Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF284233),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    // Day plan cards
                    if (viewModel.dayPlans.isEmpty)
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
                        child: Text(
                          viewModel.isLoading
                              ? 'Loading plans...'
                              : 'No plans scheduled for this date.',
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
                      itemCount: viewModel.dayPlans.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (_, index) {
                        final plan = viewModel.dayPlans[index];
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            WellnessReviewProgressScreen.routeName,
                            arguments: WellnessReviewProgressParams(
                              id: plan.id,
                              clientName: plan.clientName,
                              programmeName: plan.programmeName,
                            ),
                          ),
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
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 48.w,
                                      height: 48.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDFEBD7),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        size: 24.sp,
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
                                            plan.clientName,
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            plan.programmeName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            plan.dueLabel,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w700,
                                              color: plan.isDueToday
                                                  ? const Color(0xFF9A5A16)
                                                  : const Color(0xFF284233),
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
                                SizedBox(height: 10.h),
                                const Divider(
                                    height: 1, color: Color(0xFFEEF2EC)),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    ...List.generate(plan.habitsTotal, (i) {
                                      final done = i < plan.habitsDone;
                                      return Container(
                                        margin: EdgeInsets.only(right: 5.w),
                                        width: 18.w,
                                        height: 18.w,
                                        decoration: BoxDecoration(
                                          color: done
                                              ? const Color(0xFF395644)
                                              : Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: done
                                                ? const Color(0xFF395644)
                                                : const Color(0xFFC5CEC2),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: done
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 11.sp,
                                                color: Colors.white,
                                              )
                                            : null,
                                      );
                                    }),
                                    SizedBox(width: 6.w),
                                    Expanded(
                                      child: Text(
                                        plan.habitsCaption,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: const Color(0xFF6B736E),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'View activity ›',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF284233),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 16.h),

                    // Next plan due footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next plan due',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              viewModel.nextPlanDueSubtitle,
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: const Color(0xFF6B736E),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => showToast('Viewing all plans...'),
                          child: Text(
                            'All plans ›',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF284233),
                            ),
                          ),
                        ),
                      ],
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

class _MonthNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MonthNavBtn({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          color: const Color(0xFFEDF2E8),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, size: 20.sp, color: const Color(0xFF283C30)),
      ),
    );
  }
}

class _CalendarLegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _CalendarLegendDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7.w,
          height: 7.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5.sp,
            color: const Color(0xFF6B736E),
          ),
        ),
      ],
    );
  }
}
