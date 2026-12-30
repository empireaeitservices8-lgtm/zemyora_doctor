import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_last_coaching_session_screen.dart';
import 'package:zemyora_doctor/features/wellness/clients/view_model/wellness_client_details_view_model.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_assigned_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_edit_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessClientDetailsScreen extends StatefulWidget {
  static const routeName = '/WellnessClientDetailsScreen';

  final WellnessClientDetailsParams params;

  const WellnessClientDetailsScreen({
    super.key,
    this.params = const WellnessClientDetailsParams(),
  });

  @override
  State<WellnessClientDetailsScreen> createState() =>
      _WellnessClientDetailsScreenState();
}

class _WellnessClientDetailsScreenState
    extends State<WellnessClientDetailsScreen> {
  late final WellnessClientDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessClientDetailsViewModel(params: widget.params);
    _viewModel.fetchClientDetail();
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
                child: Consumer<WellnessClientDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            color: const Color(0xFF395644),
                            onRefresh: () =>
                                viewModel.fetchClientDetail(silent: true),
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
                                            'Client details',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Wellness goals and progress',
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
                                SizedBox(height: 18.h),

                                // Client identity row
                                Row(
                                  children: [
                                    Container(
                                      width: 58.w,
                                      height: 58.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDFEBD7),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        size: 30.sp,
                                        color: const Color(0xFF395644),
                                      ),
                                    ),
                                    SizedBox(width: 14.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            viewModel.clientName,
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            viewModel.statusCountryMeta,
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

                                // Wellness goal card
                                _ClientInfoTile(
                                  icon: Icons.eco_outlined,
                                  title: 'Wellness goal',
                                  subtitle: viewModel.wellnessGoal,
                                ),
                                SizedBox(height: 12.h),

                                // Assigned wellness plan card
                                _ClientInfoTile(
                                  icon: Icons.description_outlined,
                                  title: 'Assigned wellness plan',
                                  subtitle: viewModel.assignedPlanName,
                                  showChevron: true,
                                  onTap: () async {
                                    await Navigator.pushNamed(
                                      context,
                                      WellnessAssignedPlanScreen.routeName,
                                      arguments: viewModel.buildPlanParams(),
                                    );
                                    if (mounted) {
                                      viewModel.fetchClientDetail(silent: true);
                                    }
                                  },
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
                                SizedBox(height: 12.h),

                                // Last coaching session card
                                _ClientInfoTile(
                                  icon: Icons.calendar_today_outlined,
                                  title: 'Last coaching session',
                                  subtitle: viewModel.lastSessionSummary,
                                  showChevron: viewModel.hasLastSession,
                                  onTap: viewModel.hasLastSession
                                      ? () => Navigator.pushNamed(
                                            context,
                                            WellnessLastCoachingSessionScreen
                                                .routeName,
                                            arguments: viewModel
                                                .buildLastSessionParams(),
                                          )
                                      : null,
                                ),
                                SizedBox(height: 14.h),

                                // Weekly progress note
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Weekly progress note',
                                  hint:
                                      'Review consistency and barriers at the next check-in.',
                                  controller: viewModel.noteController,
                                  minLines: 3,
                                  numberOfLines: 4,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ),

                        // Sticky bottom Edit wellness plan CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Edit wellness plan',
                            onPressed: () async {
                              final updated = await Navigator.pushNamed(
                                context,
                                WellnessEditPlanScreen.routeName,
                                arguments: viewModel.buildPlanParams(),
                              );
                              if (updated != null && mounted) {
                                viewModel.fetchClientDetail(silent: true);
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

class _ClientInfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showChevron;
  final VoidCallback? onTap;

  const _ClientInfoTile({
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
