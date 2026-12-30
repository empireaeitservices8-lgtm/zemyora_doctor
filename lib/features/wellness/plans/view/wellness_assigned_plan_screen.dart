import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_edit_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessAssignedPlanScreen extends StatefulWidget {
  static const routeName = '/WellnessAssignedPlanScreen';

  final WellnessPlanParams params;

  const WellnessAssignedPlanScreen({
    super.key,
    this.params = const WellnessPlanParams(),
  });

  @override
  State<WellnessAssignedPlanScreen> createState() =>
      _WellnessAssignedPlanScreenState();
}

class _WellnessAssignedPlanScreenState
    extends State<WellnessAssignedPlanScreen> {
  late final WellnessPlanViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessPlanViewModel(params: widget.params);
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
                child: Consumer<WellnessPlanViewModel>(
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
                                            'Assigned wellness plan',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            "${viewModel.params.clientName}'s current programme",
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

                                // Dark green programme hero card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1F3D2F),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 44.w,
                                            height: 44.w,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF315342),
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                            child: Icon(
                                              Icons.person_outline_rounded,
                                              size: 24.sp,
                                              color: Colors.white,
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
                                                    fontSize: 15.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  viewModel.params.clientStatus,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    color: Colors.white70,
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
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Text(
                                              viewModel.params.planStatusLabel,
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF284233),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 14.h),
                                      Text(
                                        viewModel.programmeNameController.text,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        viewModel.dateRangeSummary,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Wellness goal card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42.w,
                                        height: 42.w,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEEF3EB),
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                        ),
                                        child: Icon(
                                          Icons.eco_outlined,
                                          size: 20.sp,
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
                                              'Wellness goal',
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              viewModel
                                                  .wellnessGoalController.text,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF7B837E),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Weekly habit completion card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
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
                                            'Weekly habit completion',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          Text(
                                            '${viewModel.habitPercent}%',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF284233),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 10.h),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(6.r),
                                        child: LinearProgressIndicator(
                                          value: viewModel.habitProgress,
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
                                        viewModel.habitCaption,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: const Color(0xFF7B837E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Daily habits header
                                Text(
                                  'Daily habits (${viewModel.habits.length})',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 10.h),

                                // Daily habits list
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: viewModel.habits.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 10.h),
                                  itemBuilder: (_, index) {
                                    final habit = viewModel.habits[index];
                                    return Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(14.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                        border: Border.all(
                                          color: const Color(0xFFE5EAE4),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42.w,
                                            height: 42.w,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEEF3EB),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: Icon(
                                              habit.iconData,
                                              size: 20.sp,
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
                                                  habit.title,
                                                  style: TextStyle(
                                                    fontSize: 13.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        const Color(0xFF1E2421),
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  habit.description,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    color:
                                                        const Color(0xFF7B837E),
                                                  ),
                                                ),
                                                SizedBox(height: 3.h),
                                                Text(
                                                  habit.scheduleLabel,
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        const Color(0xFF284233),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 12.h),

                                // Bottom 2-column summary pills
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SummaryInfoPill(
                                        icon: Icons.notifications_none_rounded,
                                        label: 'Daily reminder',
                                        value: viewModel.formattedReminder,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: _SummaryInfoPill(
                                        icon: Icons.calendar_today_outlined,
                                        label: 'Next check-in',
                                        value: viewModel.formattedNextCheckIn,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Edit wellness plan button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Edit wellness plan',
                            onPressed: () async {
                              final updated = await Navigator.pushNamed(
                                context,
                                WellnessEditPlanScreen.routeName,
                                arguments: viewModel.toParams(),
                              );
                              if (updated is WellnessPlanParams && mounted) {
                                viewModel.applyUpdatedParams(updated);
                              }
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

class _SummaryInfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryInfoPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3EB),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: const Color(0xFF395644)),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: const Color(0xFF6B736E),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
