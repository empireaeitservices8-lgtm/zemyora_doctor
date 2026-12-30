import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/plans/view/wellness_edit_plan_screen.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_requests_view_model.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessPlanRequestsScreen extends StatefulWidget {
  static const routeName = '/WellnessPlanRequestsScreen';

  const WellnessPlanRequestsScreen({super.key});

  @override
  State<WellnessPlanRequestsScreen> createState() =>
      _WellnessPlanRequestsScreenState();
}

class _WellnessPlanRequestsScreenState
    extends State<WellnessPlanRequestsScreen> {
  late final WellnessPlanRequestsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessPlanRequestsViewModel();
    _viewModel.fetchPlanRequests();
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
                child: Consumer<WellnessPlanRequestsViewModel>(
                  builder: (context, viewModel, _) {
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: () =>
                          viewModel.fetchPlanRequests(silent: true),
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
                                        'Plan requests',
                                        style: TextStyle(
                                          fontSize: 21.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Requests for personalised wellness plans',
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

                            if (viewModel.requests.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(18.w),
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
                                      ? 'Loading plan requests...'
                                      : 'No plan requests at the moment.',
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
                                itemCount: viewModel.requests.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 14.h),
                                itemBuilder: (_, index) {
                                  final req = viewModel.requests[index];
                                  return Container(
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 44.w,
                                              height: 44.w,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE4EFE1),
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                              ),
                                              child: Text(
                                                req.initials,
                                                style: TextStyle(
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF284233),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    req.clientName,
                                                    style: TextStyle(
                                                      fontSize: 15.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                          0xFF1E2421),
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    req.requestedLabel,
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      color: const Color(
                                                          0xFF7B837E),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 14.w,
                                                vertical: 5.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF8EAD3),
                                                borderRadius:
                                                    BorderRadius.circular(14.r),
                                              ),
                                              child: Text(
                                                req.badgeLabel,
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF8C561B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12.h),
                                        const Divider(
                                          height: 1,
                                          color: Color(0xFFEEF2EC),
                                        ),
                                        SizedBox(height: 12.h),
                                        Text(
                                          'Wellness goal',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          req.goalTitle,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            color: const Color(0xFF283C30),
                                          ),
                                        ),
                                        if (req.focusLabel.isNotEmpty) ...[
                                          SizedBox(height: 3.h),
                                          Text(
                                            req.focusLabel,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF7B837E),
                                            ),
                                          ),
                                        ],
                                        SizedBox(height: 14.h),
                                        ZemyoraPrimaryButton(
                                          text: 'Create plan',
                                          onPressed: () => Navigator.pushNamed(
                                            context,
                                            WellnessEditPlanScreen.routeName,
                                            arguments: WellnessPlanParams(
                                              clientId: req.clientId,
                                              clientName: req.clientName,
                                              wellnessGoal: req.goalTitle,
                                              isCreate: true,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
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
