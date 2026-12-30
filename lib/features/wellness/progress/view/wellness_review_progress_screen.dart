import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_edit_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/features/wellness/progress/view_model/wellness_review_progress_view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessReviewProgressScreen extends StatefulWidget {
  static const routeName = '/WellnessReviewProgressScreen';

  final WellnessReviewProgressParams params;

  const WellnessReviewProgressScreen({
    super.key,
    this.params = const WellnessReviewProgressParams(),
  });

  @override
  State<WellnessReviewProgressScreen> createState() =>
      _WellnessReviewProgressScreenState();
}

class _WellnessReviewProgressScreenState
    extends State<WellnessReviewProgressScreen> {
  late final WellnessReviewProgressViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessReviewProgressViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildStatusDot(HabitDayStatus status) {
    switch (status) {
      case HabitDayStatus.done:
        return Container(
          width: 21.w,
          height: 21.w,
          decoration: const BoxDecoration(
            color: Color(0xFF395644),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            size: 13.sp,
            color: Colors.white,
          ),
        );
      case HabitDayStatus.notDone:
        return Container(
          width: 21.w,
          height: 21.w,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFF8EAD3),
            shape: BoxShape.circle,
          ),
          child: Container(
            width: 7.w,
            height: 1.8.h,
            decoration: BoxDecoration(
              color: const Color(0xFFB57C3C),
              borderRadius: BorderRadius.circular(1.r),
            ),
          ),
        );
      case HabitDayStatus.notDue:
        return Container(
          width: 21.w,
          height: 21.w,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD6DDD4),
              width: 1.1,
            ),
          ),
        );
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
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F7F1),
          resizeToAvoidBottomInset: true,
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
                child: Consumer<WellnessReviewProgressViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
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
                                            'Review progress',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Progress submitted • ${viewModel.params.submittedDateLabel}',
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
                                SizedBox(height: 16.h),

                                // Client identity row
                                Row(
                                  children: [
                                    Container(
                                      width: 52.w,
                                      height: 52.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDFEBD7),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        size: 26.sp,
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
                                            viewModel.params.clientName,
                                            style: TextStyle(
                                              fontSize: 17.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            viewModel.params.programmeName,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8EAD3),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                      ),
                                      child: Text(
                                        'To review',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF8C561B),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 14.h),

                                // Habit completion card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Habit completion',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          Text(
                                            '${viewModel.completionPercent}%',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF284233),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(6.r),
                                        child: LinearProgressIndicator(
                                          value: viewModel.completionProgress,
                                          minHeight: 7.h,
                                          backgroundColor:
                                              const Color(0xFFEDF2E8),
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                  Color>(
                                            Color(0xFF395644),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        viewModel.completionCaption,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: const Color(0xFF7B837E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Client's habit updates header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Client's habit updates",
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                    Text(
                                      viewModel.dateRangeLabel,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF284233),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),

                                // Habit calendar grid card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.fromLTRB(
                                      12.w, 12.h, 10.w, 12.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      // Day headers
                                      Row(
                                        children: [
                                          SizedBox(width: 112.w),
                                          ...viewModel.calendarDays.map(
                                            (day) => Expanded(
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 4.h,
                                                ),
                                                decoration: day.isToday
                                                    ? BoxDecoration(
                                                        color: const Color(
                                                            0xFFEDF2E8),
                                                        borderRadius:
                                                            BorderRadius.vertical(
                                                          top: Radius.circular(
                                                              8.r),
                                                        ),
                                                      )
                                                    : null,
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      day.letter,
                                                      style: TextStyle(
                                                        fontSize: 10.sp,
                                                        color: const Color(
                                                            0xFF7B837E),
                                                      ),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      day.dateNum,
                                                      style: TextStyle(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: day.isToday
                                                            ? const Color(
                                                                0xFF284233)
                                                            : const Color(
                                                                0xFF1E2421),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 6.h),

                                      // Habit rows
                                      ...viewModel.habitRows.map((row) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 6.h),
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 112.w,
                                                child: Text(
                                                  row.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        const Color(0xFF1E2421),
                                                  ),
                                                ),
                                              ),
                                              ...List.generate(
                                                row.statuses.length,
                                                (colIdx) => Expanded(
                                                  child: Center(
                                                    child: _buildStatusDot(
                                                      row.statuses[colIdx],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                      SizedBox(height: 8.h),

                                      // Legend
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _LegendItem(
                                            dot: _buildStatusDot(
                                                HabitDayStatus.done),
                                            label: 'Done',
                                          ),
                                          _LegendItem(
                                            dot: _buildStatusDot(
                                                HabitDayStatus.notDone),
                                            label: 'Not done',
                                          ),
                                          _LegendItem(
                                            dot: _buildStatusDot(
                                                HabitDayStatus.notDue),
                                            label: 'Not due',
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Client's note
                                Text(
                                  "Client's note",
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
                                    ),
                                  ),
                                  child: Text(
                                    viewModel.clientNote,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      color: const Color(0xFF283C30),
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Your written feedback
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Your written feedback',
                                  hint: 'Write encouraging guidance...',
                                  controller: viewModel.feedbackController,
                                  minLines: 3,
                                  numberOfLines: 4,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                                SizedBox(height: 12.h),

                                // Next check-in date picker
                                CustomTextField(
                                  key: ValueKey(
                                      'rp_next_${viewModel.formattedNextCheckIn}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Next check-in',
                                  initialValue: viewModel.formattedNextCheckIn,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: viewModel.nextCheckInDate,
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime.now().add(
                                        const Duration(days: 730),
                                      ),
                                    );
                                    if (picked != null) {
                                      viewModel.setNextCheckInDate(picked);
                                    }
                                  },
                                  suffixWidget: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Bottom Edit plan + Send & mark reviewed row
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  WellnessEditPlanScreen.routeName,
                                  arguments: WellnessPlanParams(
                                    clientName: viewModel.params.clientName,
                                    programmeName:
                                        viewModel.params.programmeName,
                                  ),
                                ),
                                child: Container(
                                  height: 50.h,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 22.w),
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
                                    'Edit plan',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: ZemyoraPrimaryButton(
                                  text: 'Send & mark reviewed',
                                  isLoading: viewModel.isLoading,
                                  onPressed: () =>
                                      viewModel.sendAndMarkReviewed(context),
                                ),
                              ),
                            ],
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

class _LegendItem extends StatelessWidget {
  final Widget dot;
  final String label;

  const _LegendItem({
    required this.dot,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.scale(scale: 0.8, child: dot),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: const Color(0xFF6B736E),
          ),
        ),
      ],
    );
  }
}
