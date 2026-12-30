import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/schedule/model/schedule_slot_model.dart';
import 'package:zemyora_doctor/features/doctor/schedule/view_model/daily_schedule_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class DailyScheduleScreen extends StatefulWidget {
  static const routeName = '/DailyScheduleScreen';

  const DailyScheduleScreen({super.key});

  @override
  State<DailyScheduleScreen> createState() => _DailyScheduleScreenState();
}

class _DailyScheduleScreenState extends State<DailyScheduleScreen> {
  late final DailyScheduleViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DailyScheduleViewModel();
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
                child: Consumer<DailyScheduleViewModel>(
                  builder: (context, viewModel, _) {
                    final selectedDay = viewModel.selectedDay;

                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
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
                                            selectedDay.fullDateLabel,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),

                                // Day / Week segmented control
                                Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEDF2E8),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Row(
                                    children: [
                                      _ScheduleModeTab(
                                        label: 'Day',
                                        isSelected: viewModel.viewMode ==
                                            ScheduleViewMode.day,
                                        onTap: () => viewModel
                                            .setViewMode(ScheduleViewMode.day),
                                      ),
                                      _ScheduleModeTab(
                                        label: 'Week',
                                        isSelected: viewModel.viewMode ==
                                            ScheduleViewMode.week,
                                        onTap: () => viewModel
                                            .setViewMode(ScheduleViewMode.week),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 18.h),

                                // Month header + arrows
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      viewModel.monthTitle,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: viewModel.previousDay,
                                          child: Padding(
                                            padding: EdgeInsets.all(4.w),
                                            child: Icon(
                                              Icons.chevron_left_rounded,
                                              size: 22.sp,
                                              color: const Color(0xFF4F5A53),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        GestureDetector(
                                          onTap: viewModel.nextDay,
                                          child: Padding(
                                            padding: EdgeInsets.all(4.w),
                                            child: Icon(
                                              Icons.chevron_right_rounded,
                                              size: 22.sp,
                                              color: const Color(0xFF4F5A53),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),

                                // 7-day strip
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: List.generate(
                                    viewModel.days.length,
                                    (index) {
                                      final day = viewModel.days[index];
                                      final isSelected =
                                          index == viewModel.selectedDayIndex;
                                      return GestureDetector(
                                        onTap: () => viewModel.selectDay(index),
                                        child: Column(
                                          children: [
                                            Text(
                                              day.weekdayInitial,
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                fontWeight: FontWeight.w500,
                                                color: const Color(0xFF7B837E),
                                              ),
                                            ),
                                            SizedBox(height: 6.h),
                                            AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 160,
                                              ),
                                              width: 42.w,
                                              height: 44.h,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? const Color(0xFF395644)
                                                    : Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? const Color(0xFF395644)
                                                      : const Color(0xFFE5EAE4),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                day.dayNumber.toString(),
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : const Color(0xFF1E2421),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 18.h),

                                // Day Timeline OR Weekly Calendar Grid
                                if (viewModel.viewMode == ScheduleViewMode.day)
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: selectedDay.slots.length,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: 10.h),
                                    itemBuilder: (context, index) {
                                      final slot = selectedDay.slots[index];
                                      return _TimelineSlotRow(slot: slot);
                                    },
                                  )
                                else
                                  _WeeklyCalendarGrid(
                                    hours: viewModel.weeklyHours,
                                    matrix: viewModel.weeklyMatrix,
                                    onCellTap: (dayIdx, hour, type) {
                                      viewModel.selectDay(dayIdx);
                                      final label = switch (type) {
                                        ScheduleSlotType.available =>
                                          'Available',
                                        ScheduleSlotType.booked => 'Booked',
                                        ScheduleSlotType.followUp =>
                                          'Follow-up',
                                        ScheduleSlotType.blocked => 'Blocked',
                                        null => 'Open',
                                      };
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${viewModel.days[dayIdx].fullDateLabel} • $hour — $label',
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                SizedBox(height: 16.h),

                                // Legend pills
                                Row(
                                  children: [
                                    Expanded(
                                      child: _LegendChip(
                                        label: 'Available',
                                        bgColor: const Color(0xFFD9E8D3),
                                        textColor: const Color(0xFF284233),
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Expanded(
                                      child: _LegendChip(
                                        label: 'Booked',
                                        bgColor: const Color(0xFFB5CEB1),
                                        textColor: const Color(0xFF1E3527),
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Expanded(
                                      child: _LegendChip(
                                        label: 'Follow-up',
                                        bgColor: const Color(0xFFF8EAD3),
                                        textColor: const Color(0xFF8C561B),
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Expanded(
                                      child: _LegendChip(
                                        label: 'Blocked',
                                        bgColor: const Color(0xFFEAEEE8),
                                        textColor: const Color(0xFF5D6660),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Set availability button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Set availability',
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Opening availability setup...'),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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

class _ScheduleModeTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ScheduleModeTab({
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

class _TimelineSlotRow extends StatelessWidget {
  final ScheduleSlotModel slot;

  const _TimelineSlotRow({required this.slot});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 48.w,
          child: Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Text(
              slot.time,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF5D6660),
              ),
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: const Color(0xFFE5EAE4),
                  width: 1,
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Container(
                      width: 4.5.w,
                      color: slot.accentColor,
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slot.title,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              slot.subtitle,
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: const Color(0xFF707873),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeeklyCalendarGrid extends StatelessWidget {
  final List<String> hours;
  final List<List<ScheduleSlotType?>> matrix;
  final void Function(int dayIndex, String hour, ScheduleSlotType? type)
      onCellTap;

  const _WeeklyCalendarGrid({
    required this.hours,
    required this.matrix,
    required this.onCellTap,
  });

  Color _cellColor(ScheduleSlotType? type) {
    return switch (type) {
      ScheduleSlotType.available => const Color(0xFFD9E6D2),
      ScheduleSlotType.booked => const Color(0xFFB3CBB0),
      ScheduleSlotType.followUp => const Color(0xFFF6E7CE),
      ScheduleSlotType.blocked => const Color(0xFFDCE2DA),
      null => Colors.white,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(hours.length, (rowIndex) {
        final hour = hours[rowIndex];
        final row = matrix[rowIndex];
        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Row(
            children: [
              SizedBox(
                width: 44.w,
                child: Text(
                  hour,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B736E),
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  children: List.generate(row.length * 2 - 1, (i) {
                    if (i.isOdd) return SizedBox(width: 6.w);
                    final colIndex = i ~/ 2;
                    final type = row[colIndex];
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onCellTap(colIndex, hour, type),
                        child: Container(
                          height: 36.h,
                          decoration: BoxDecoration(
                            color: _cellColor(type),
                            borderRadius: BorderRadius.circular(9.r),
                            border: Border.all(
                              color: type == null
                                  ? const Color(0xFFE3E8E0)
                                  : Colors.transparent,
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _LegendChip({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
