import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/yoga_participants_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaParticipantsScreen extends StatefulWidget {
  static const routeName = '/YogaParticipantsScreen';

  final YogaParticipantsParams params;

  const YogaParticipantsScreen({
    super.key,
    this.params = const YogaParticipantsParams(),
  });

  @override
  State<YogaParticipantsScreen> createState() => _YogaParticipantsScreenState();
}

class _YogaParticipantsScreenState extends State<YogaParticipantsScreen> {
  late final YogaParticipantsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaParticipantsViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchParticipants();
    });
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
                child: Consumer<YogaParticipantsViewModel>(
                  builder: (context, viewModel, _) {
                    final participants = viewModel.participants;
                    return Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            color: const Color(0xFF395644),
                            onRefresh: () =>
                                viewModel.fetchParticipants(showLoader: false),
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
                                              'Participants',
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
                                              viewModel.subtitle,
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

                                  // Confirmed bookings progress card
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(16.w),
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
                                        Text(
                                          'Confirmed bookings',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: const Color(0xFF6B736E),
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Row(
                                          children: [
                                            Text(
                                              '${viewModel.bookedCount} / ${viewModel.capacity}',
                                              style: TextStyle(
                                                fontSize: 22.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    const Color(0xFF284233),
                                              ),
                                            ),
                                            SizedBox(width: 20.w),
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(6.r),
                                                child: LinearProgressIndicator(
                                                  value: viewModel
                                                      .bookingProgress,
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
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 14.h),

                                  if (viewModel.isLoading &&
                                      viewModel.data == null)
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 48.h),
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF395644),
                                          strokeWidth: 2.5,
                                        ),
                                      ),
                                    )
                                  else if (viewModel.errorMessage != null &&
                                      viewModel.data == null)
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 26.h,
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
                                            size: 28.sp,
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
                                            onPressed: () =>
                                                viewModel.fetchParticipants(),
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
                                  else if (participants.isEmpty)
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
                                            Icons.people_outline_rounded,
                                            size: 28.sp,
                                            color: const Color(0xFF8C9790),
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            'No participants booked yet.',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: participants.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 10.h),
                                      itemBuilder: (_, index) {
                                        final item = participants[index];
                                        return Container(
                                          padding: EdgeInsets.all(12.w),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(16.r),
                                            border: Border.all(
                                              color: const Color(0xFFE5EAE4),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 44.w,
                                                height: 44.w,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFEEF3EB),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12.r),
                                                ),
                                                child: Icon(
                                                  Icons.person_outline_rounded,
                                                  size: 22.sp,
                                                  color:
                                                      const Color(0xFF395644),
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.name,
                                                      style: TextStyle(
                                                        fontSize: 13.5.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF1E2421),
                                                      ),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      item.statusLine,
                                                      style: TextStyle(
                                                        fontSize: 11.5.sp,
                                                        color: const Color(
                                                            0xFF7B837E),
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
                                  SizedBox(height: 14.h),

                                  // Attendance info banner
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECF2E7),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(top: 1.h),
                                          child: Icon(
                                            Icons.people_outline_rounded,
                                            size: 19.sp,
                                            color: const Color(0xFF283C30),
                                          ),
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Attendance',
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 3.h),
                                              Text(
                                                'During class, this list shows joined and absent learners.',
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF5C6B61),
                                                  height: 1.4,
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

                        // Sticky bottom Back to session CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Back to session',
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
