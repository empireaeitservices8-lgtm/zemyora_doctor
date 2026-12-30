import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/clients/view_model/wellness_last_coaching_session_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessLastCoachingSessionParams {
  final int clientId;
  final String clientName;
  final String statusCountryMeta;
  final String sessionDateHeader;
  final String sessionTitle;
  final String sessionDateTime;
  final String coachingTopic;
  final String coachingFormat;
  final String coachingSummary;
  final String recommendedCheckIn;

  const WellnessLastCoachingSessionParams({
    this.clientId = 1,
    this.clientName = '',
    this.statusCountryMeta = '',
    this.sessionDateHeader = '',
    this.sessionTitle = 'Completed session',
    this.sessionDateTime = '',
    this.coachingTopic = '',
    this.coachingFormat = '',
    this.coachingSummary = '',
    this.recommendedCheckIn = '',
  });
}

class WellnessLastCoachingSessionScreen extends StatefulWidget {
  static const routeName = '/WellnessLastCoachingSessionScreen';

  final WellnessLastCoachingSessionParams params;

  const WellnessLastCoachingSessionScreen({
    super.key,
    this.params = const WellnessLastCoachingSessionParams(),
  });

  @override
  State<WellnessLastCoachingSessionScreen> createState() =>
      _WellnessLastCoachingSessionScreenState();
}

class _WellnessLastCoachingSessionScreenState
    extends State<WellnessLastCoachingSessionScreen> {
  late final WellnessLastCoachingSessionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessLastCoachingSessionViewModel(params: widget.params);
    _viewModel.fetchLastSession();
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
                child: Consumer<WellnessLastCoachingSessionViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            color: const Color(0xFF395644),
                            onRefresh: () =>
                                viewModel.fetchLastSession(silent: true),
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
                                              'Last coaching session',
                                              style: TextStyle(
                                                fontSize: 21.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                                letterSpacing: -0.3,
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              viewModel
                                                      .sessionDateHeader
                                                      .isNotEmpty
                                                  ? 'Session history • ${viewModel.sessionDateHeader}'
                                                  : 'Session history',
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

                                  // Completed session card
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
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28.w,
                                          height: 28.w,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFDFECDB),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: 16.sp,
                                            color: const Color(0xFF284233),
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                viewModel.sessionTitle,
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                viewModel.sessionDateTime,
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF7B837E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 16.h),

                                  // Coaching topic card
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
                                                viewModel.coachingTopic,
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                viewModel.coachingFormat,
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF7B837E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 16.h),

                                  // Coaching summary
                                  Text(
                                    'Coaching summary',
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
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
                                    child: Text(
                                      viewModel.coachingSummary.isNotEmpty
                                          ? viewModel.coachingSummary
                                          : 'No coaching summary recorded.',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        color: const Color(0xFF283C30),
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),

                                  // Recommended check-in card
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
                                            Icons.calendar_today_outlined,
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
                                                'Recommended check-in',
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                viewModel.recommendedCheckIn
                                                        .isNotEmpty
                                                    ? viewModel
                                                        .recommendedCheckIn
                                                    : 'Not scheduled',
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF7B837E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Sticky bottom Back to client CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Back to client',
                            onPressed: () => Navigator.pop(context),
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
