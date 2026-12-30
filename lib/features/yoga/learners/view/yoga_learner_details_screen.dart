import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/learners/model/yoga_learners_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/view/yoga_personalised_programme_screen.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_learner_details_view_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_personalised_programme_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaLearnerDetailsScreen extends StatefulWidget {
  static const routeName = '/YogaLearnerDetailsScreen';

  final YogaLearnerDetailsParams params;

  const YogaLearnerDetailsScreen({
    super.key,
    this.params = const YogaLearnerDetailsParams(),
  });

  @override
  State<YogaLearnerDetailsScreen> createState() =>
      _YogaLearnerDetailsScreenState();
}

class _YogaLearnerDetailsScreenState extends State<YogaLearnerDetailsScreen> {
  late final YogaLearnerDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaLearnerDetailsViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchLearnerDetails();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openProgrammeEditor(BuildContext context) async {
    final result = await Navigator.pushNamed(
      context,
      YogaPersonalisedProgrammeScreen.routeName,
      arguments: YogaPersonalisedProgrammeParams(
        learnerId: _viewModel.learnerId,
        learnerFirstName: _viewModel.firstName,
        initialProgramme: _viewModel.hasProgramme
            ? _viewModel.assignedProgrammeName
            : '',
        initialLevel:
            _viewModel.level.isNotEmpty ? _viewModel.level : 'Beginner',
      ),
    );
    if (result is YogaLearnerDetailModel) {
      _viewModel.applyUpdatedDetail(result);
    } else if (result is YogaAssignedProgrammeResult) {
      _viewModel.applyAssignedProgramme(result);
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
                child: Consumer<YogaLearnerDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    final prog = viewModel.assignedProgrammeModel;
                    return Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            color: const Color(0xFF395644),
                            onRefresh: () => viewModel.fetchLearnerDetails(
                              showLoader: false,
                            ),
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 25.h),
                                  // Header row
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                              'Learner details',
                                              style: TextStyle(
                                                fontSize: 21.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    const Color(0xFF1E2421),
                                                letterSpacing: -0.3,
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              'Wellness progress',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color:
                                                    const Color(0xFF6B736E),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 18.h),

                                  if (viewModel.isLoading &&
                                      viewModel.detail == null)
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 120.h),
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF395644),
                                          strokeWidth: 2.5,
                                        ),
                                      ),
                                    )
                                  else if (viewModel.errorMessage != null &&
                                      viewModel.detail == null)
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 28.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                        border: Border.all(
                                          color: const Color(0xFFE5EAE4),
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.error_outline_rounded,
                                            size: 30.sp,
                                            color: const Color(0xFF8C9790),
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            viewModel.errorMessage!,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                          SizedBox(height: 12.h),
                                          TextButton(
                                            onPressed: () => viewModel
                                                .fetchLearnerDetails(),
                                            child: Text(
                                              'Retry',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    const Color(0xFF395644),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else ...[
                                    // Learner identity row
                                    Row(
                                      children: [
                                        Container(
                                          width: 58.w,
                                          height: 58.w,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDFEBD7),
                                            borderRadius:
                                                BorderRadius.circular(16.r),
                                          ),
                                          child: Text(
                                            viewModel.initials,
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF284233),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 14.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                viewModel.name,
                                                style: TextStyle(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              if (viewModel
                                                  .metaLine.isNotEmpty) ...[
                                                SizedBox(height: 3.h),
                                                Text(
                                                  viewModel.metaLine,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    color:
                                                        const Color(0xFF6B736E),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 16.h),

                                    if (viewModel.hasAssignedBanner) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14.w,
                                          vertical: 12.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECF2E7),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 22.w,
                                              height: 22.w,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFF395644),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.check_rounded,
                                                size: 14.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(width: 10.w),
                                            Text(
                                              'Programme assigned successfully',
                                              style: TextStyle(
                                                fontSize: 12.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 12.h),
                                    ],

                                    // Assigned programme card
                                    if (prog != null)
                                      GestureDetector(
                                        onTap: () =>
                                            _openProgrammeEditor(context),
                                        child: Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(14.w),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(16.r),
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
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'Assigned programme',
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      color: const Color(
                                                          0xFF6B736E),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 10.w,
                                                      vertical: 3.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFECF2E7),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12.r),
                                                    ),
                                                    child: Text(
                                                      prog.displayStatus,
                                                      style: TextStyle(
                                                        fontSize: 10.5.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF284233),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                prog.name,
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              if (prog.metaSummary
                                                  .isNotEmpty) ...[
                                                SizedBox(height: 2.h),
                                                Text(
                                                  prog.metaSummary,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    color:
                                                        const Color(0xFF7B837E),
                                                  ),
                                                ),
                                              ],
                                              if (prog.dailyPractices
                                                  .isNotEmpty) ...[
                                                SizedBox(height: 10.h),
                                                const Divider(
                                                  height: 1,
                                                  color: Color(0xFFEEF2EC),
                                                ),
                                                SizedBox(height: 10.h),
                                                ...prog.dailyPractices
                                                    .where(
                                                        (e) => e.practice != null)
                                                    .map(
                                                      (entry) => Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                bottom: 6.h),
                                                        child:
                                                            _ScheduledPracticeRow(
                                                          title: entry
                                                              .practice!.title,
                                                          duration: entry
                                                              .practice!
                                                              .durationLabel,
                                                        ),
                                                      ),
                                                    ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      )
                                    else
                                      _LearnerInfoCard(
                                        icon: Icons.menu_book_outlined,
                                        title: 'Assigned programme',
                                        subtitle:
                                            viewModel.assignedProgrammeName,
                                        showChevron: true,
                                        onTap: () =>
                                            _openProgrammeEditor(context),
                                      ),
                                    SizedBox(height: 12.h),

                                    // Weekly practice progress card
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(14.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(16.r),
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
                                                prog != null
                                                    ? 'Weekly practice so far'
                                                    : 'Weekly practice',
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              Text(
                                                '${viewModel.weeklyPercent}%',
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF284233),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10.h),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6.r),
                                            child: LinearProgressIndicator(
                                              value: viewModel.weeklyProgress,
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
                                            viewModel.weeklyCaption,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF7B837E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 12.h),

                                    // Attendance card
                                    _LearnerInfoCard(
                                      icon: Icons.calendar_today_outlined,
                                      title: 'Attendance',
                                      subtitle: viewModel.attendanceSubtitle,
                                    ),
                                    SizedBox(height: 14.h),

                                    // Weekly report / note
                                    CustomTextField(
                                      padding: EdgeInsets.zero,
                                      label: 'Weekly report / note',
                                      hint:
                                          'Review progress at the next check-in.',
                                      controller: viewModel.reportController,
                                      minLines: 3,
                                      numberOfLines: 4,
                                      borderRadius: 14.r,
                                      contentPadding: EdgeInsets.all(14.w),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Bottom action buttons
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: viewModel.saveWeeklyReport,
                                child: Container(
                                  width: double.infinity,
                                  height: 50.h,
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
                                    'Save weekly report',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              ZemyoraPrimaryButton(
                                text: viewModel.hasProgramme
                                    ? 'Edit programme'
                                    : 'Assign or edit programme',
                                onPressed: () => _openProgrammeEditor(context),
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

class _LearnerInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showChevron;
  final VoidCallback? onTap;

  const _LearnerInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 20.sp, color: const Color(0xFF395644)),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: const Color(0xFF5D6660),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledPracticeRow extends StatelessWidget {
  final String title;
  final String duration;

  const _ScheduledPracticeRow({
    required this.title,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFF283C30),
            ),
          ),
        ),
        Text(
          duration,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF284233),
          ),
        ),
      ],
    );
  }
}
