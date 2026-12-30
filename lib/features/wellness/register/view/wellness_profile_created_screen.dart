import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/profile/view/wellness_coaching_setup_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view_model/wellness_profile_created_view_model.dart';
import 'package:zemyora_doctor/widgets/animated_success_emblem.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_logo_widget.dart';

class WellnessProfileCreatedParams {
  final String phoneNumber;

  const WellnessProfileCreatedParams({this.phoneNumber = ''});
}

class WellnessProfileCreatedScreen extends StatefulWidget {
  static const routeName = '/WellnessProfileCreatedScreen';

  final WellnessProfileCreatedParams params;

  const WellnessProfileCreatedScreen({
    super.key,
    this.params = const WellnessProfileCreatedParams(),
  });

  @override
  State<WellnessProfileCreatedScreen> createState() =>
      _WellnessProfileCreatedScreenState();
}

class _WellnessProfileCreatedScreenState
    extends State<WellnessProfileCreatedScreen> {
  late final WellnessProfileCreatedViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessProfileCreatedViewModel(
      phoneNumber: widget.params.phoneNumber,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showCoachingSetupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (sheetCtx) {
        return ChangeNotifierProvider.value(
          value: _viewModel,
          child: Consumer<WellnessProfileCreatedViewModel>(
            builder: (ctx, vm, _) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20.w,
                  12.h,
                  20.w,
                  MediaQuery.of(ctx).viewInsets.bottom + 24.h,
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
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
                        SizedBox(height: 16.h),
                        Text(
                          'Coaching setup',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Set your session fees and available time slots.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Session fees row
                        Row(
                          children: [
                            Expanded(
                              child: _SetupFeeBox(
                                label: 'Individual (₹)',
                                controller: vm.individualFeeController,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _SetupFeeBox(
                                label: 'Group (₹)',
                                controller: vm.groupFeeController,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),

                        Text(
                          'Available days',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: List.generate(
                            WellnessProfileCreatedViewModel.dayInitials.length *
                                    2 -
                                1,
                            (i) {
                              if (i.isOdd) return SizedBox(width: 6.w);
                              final idx = i ~/ 2;
                              final isSelected = vm.selectedDays[idx];
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => vm.toggleDay(idx),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    height: 42.h,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF395644)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF395644)
                                            : const Color(0xFFE5EAE4),
                                      ),
                                    ),
                                    child: Text(
                                      WellnessProfileCreatedViewModel
                                          .dayInitials[idx],
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF1E2421),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 14.h),

                        // Start & end time
                        Row(
                          children: [
                            Expanded(
                              child: _SetupTimeTile(
                                label: 'Start time',
                                value: vm.formattedStartTime,
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: ctx,
                                    initialTime: vm.startTime,
                                  );
                                  if (picked != null) vm.setStartTime(picked);
                                },
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _SetupTimeTile(
                                label: 'End time',
                                value: vm.formattedEndTime,
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: ctx,
                                    initialTime: vm.endTime,
                                  );
                                  if (picked != null) vm.setEndTime(picked);
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),

                        ZemyoraPrimaryButton(
                          text: 'Save coaching setup',
                          onPressed: () {
                            if (vm.saveCoachingSetup()) {
                              Navigator.pop(ctx);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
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
          resizeToAvoidBottomInset: false,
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
                child: Consumer<WellnessProfileCreatedViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              children: [
                                SizedBox(height: 36.h),
                                const ZemyoraLogoWidget(
                                  size: 68,
                                  color: Color(0xFFB58E4E),
                                ),
                                SizedBox(height: 32.h),
                                const AnimatedSuccessEmblem(size: 108),
                                SizedBox(height: 26.h),
                                Text(
                                  'Profile created\nsuccessfully!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 25.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                    height: 1.25,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'Welcome to Zemyora Wellness Coach. Set your fees and availability before offering coaching sessions.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: const Color(0xFF6B736E),
                                    height: 1.5,
                                  ),
                                ),
                                SizedBox(height: 30.h),

                                // Coaching setup card
                                GestureDetector(
                                  onTap: () async {
                                    final saved = await Navigator.pushNamed(
                                      context,
                                      WellnessCoachingSetupScreen.routeName,
                                      arguments: WellnessCoachingSetupParams(
                                        phoneNumber: widget.params.phoneNumber,
                                        isOnboarding: true,
                                      ),
                                    );
                                    if (saved == true && mounted) {
                                      viewModel.markCoachingSetupDone();
                                    }
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: viewModel.isCoachingSetupDone
                                            ? const Color(0xFF395644)
                                            : const Color(0xFFE5EAE4),
                                        width: viewModel.isCoachingSetupDone
                                            ? 1.2
                                            : 1,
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
                                            viewModel.isCoachingSetupDone
                                                ? Icons
                                                    .check_circle_outline_rounded
                                                : Icons.calendar_today_outlined,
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
                                                'Coaching setup',
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                viewModel.isCoachingSetupDone
                                                    ? 'Fees & availability configured'
                                                    : 'Session fees and available time slots',
                                                style: TextStyle(
                                                  fontSize: 11.5.sp,
                                                  color: viewModel
                                                          .isCoachingSetupDone
                                                      ? const Color(0xFF395644)
                                                      : const Color(0xFF7B837E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          viewModel.isCoachingSetupDone
                                              ? Icons.check_rounded
                                              : Icons.chevron_right_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF395644),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Your coaching workspace info banner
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
                                          Icons.eco_outlined,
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
                                              'Your coaching workspace',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              'Manage bookings, guide wellness programmes and track client progress.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF5C6B61),
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Only show Continue button after Coaching setup is completed
                        if (viewModel.isCoachingSetupDone)
                          Padding(
                            padding:
                                EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 22.h),
                            child: ZemyoraPrimaryButton(
                              text: 'Continue',
                              onPressed: () =>
                                  viewModel.continueToPending(context),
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

class _SetupFeeBox extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _SetupFeeBox({
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE5EAE4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: const Color(0xFF6B736E),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E2421),
            ),
            decoration: const InputDecoration(
              filled: false,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupTimeTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SetupTimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFE5EAE4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: const Color(0xFF6B736E),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E2421),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
