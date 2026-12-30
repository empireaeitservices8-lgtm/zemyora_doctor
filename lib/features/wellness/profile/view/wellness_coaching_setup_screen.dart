import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/profile/view_model/wellness_coaching_setup_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessCoachingSetupParams {
  final String phoneNumber;
  final bool isOnboarding;

  const WellnessCoachingSetupParams({
    this.phoneNumber = '',
    this.isOnboarding = false,
  });
}

class WellnessCoachingSetupScreen extends StatefulWidget {
  static const routeName = '/WellnessCoachingSetupScreen';

  final WellnessCoachingSetupParams params;

  const WellnessCoachingSetupScreen({
    super.key,
    this.params = const WellnessCoachingSetupParams(),
  });

  @override
  State<WellnessCoachingSetupScreen> createState() =>
      _WellnessCoachingSetupScreenState();
}

class _WellnessCoachingSetupScreenState
    extends State<WellnessCoachingSetupScreen> {
  late final WellnessCoachingSetupViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessCoachingSetupViewModel(
      phoneNumber: widget.params.phoneNumber,
      isOnboarding: widget.params.isOnboarding,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showOptionSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (ctx, index) {
                  final item = options[index];
                  final isSelected = item == selectedValue;
                  return ListTile(
                    title: Text(
                      item,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Color(0xFF395644),
                          )
                        : null,
                    onTap: () {
                      onSelected(item);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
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
                child: Consumer<WellnessCoachingSetupViewModel>(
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
                                            'Coaching setup',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Set fees and your available hours',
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

                                // Individual & Group fee row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        padding: EdgeInsets.zero,
                                        label: 'Individual session fee',
                                        hint: '500',
                                        controller:
                                            viewModel.individualFeeController,
                                        kbType: TextInputType.number,
                                        borderRadius: 14.r,
                                        prefixWidget: Padding(
                                          padding: EdgeInsets.only(
                                            left: 12.w,
                                            right: 4.w,
                                          ),
                                          child: Text(
                                            '₹',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF283C30),
                                            ),
                                          ),
                                        ),
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(5),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        padding: EdgeInsets.zero,
                                        label: 'Group session fee',
                                        hint: '250',
                                        controller:
                                            viewModel.groupFeeController,
                                        kbType: TextInputType.number,
                                        borderRadius: 14.r,
                                        prefixWidget: Padding(
                                          padding: EdgeInsets.only(
                                            left: 12.w,
                                            right: 4.w,
                                          ),
                                          child: Text(
                                            '₹',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF283C30),
                                            ),
                                          ),
                                        ),
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(5),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),

                                // Working days
                                Text(
                                  'Working days',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Row(
                                  children: List.generate(
                                    WellnessCoachingSetupViewModel
                                                .dayInitials.length *
                                            2 -
                                        1,
                                    (i) {
                                      if (i.isOdd) return SizedBox(width: 6.w);
                                      final index = i ~/ 2;
                                      final isSelected =
                                          viewModel.selectedDays[index];
                                      return Expanded(
                                        child: GestureDetector(
                                          onTap: () =>
                                              viewModel.toggleDay(index),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 160,
                                            ),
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
                                              WellnessCoachingSetupViewModel
                                                  .dayInitials[index],
                                              style: TextStyle(
                                                fontSize: 13.sp,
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

                                // Start time & End time
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wcs_start_${viewModel.formattedStartTime}'),
                                        label: 'Start time',
                                        initialValue:
                                            viewModel.formattedStartTime,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () async {
                                          final picked = await showTimePicker(
                                            context: context,
                                            initialTime: viewModel.startTime,
                                          );
                                          if (picked != null) {
                                            viewModel.setStartTime(picked);
                                          }
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wcs_end_${viewModel.formattedEndTime}'),
                                        label: 'End time',
                                        initialValue:
                                            viewModel.formattedEndTime,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () async {
                                          final picked = await showTimePicker(
                                            context: context,
                                            initialTime: viewModel.endTime,
                                          );
                                          if (picked != null) {
                                            viewModel.setEndTime(picked);
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                // Session duration & Buffer
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wcs_dur_${viewModel.sessionDuration}'),
                                        label: 'Session duration',
                                        initialValue: viewModel.sessionDuration,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Session duration',
                                          options:
                                              WellnessCoachingSetupViewModel
                                                  .durationOptions,
                                          selectedValue:
                                              viewModel.sessionDuration,
                                          onSelected:
                                              viewModel.setSessionDuration,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wcs_buf_${viewModel.bufferDuration}'),
                                        label: 'Buffer',
                                        initialValue: viewModel.bufferDuration,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Buffer between sessions',
                                          options:
                                              WellnessCoachingSetupViewModel
                                                  .bufferOptions,
                                          selectedValue:
                                              viewModel.bufferDuration,
                                          onSelected:
                                              viewModel.setBufferDuration,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // Time zone
                                CustomTextField(
                                  key: ValueKey('wcs_tz_${viewModel.timeZone}'),
                                  label: 'Time zone',
                                  initialValue: viewModel.timeZone,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select time zone',
                                    options: WellnessCoachingSetupViewModel
                                        .timeZoneOptions,
                                    selectedValue: viewModel.timeZone,
                                    onSelected: viewModel.setTimeZone,
                                  ),
                                  onSuffixTap: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select time zone',
                                    options: WellnessCoachingSetupViewModel
                                        .timeZoneOptions,
                                    selectedValue: viewModel.timeZone,
                                    onSelected: viewModel.setTimeZone,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.language_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Direct client bookings banner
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
                                          Icons.calendar_today_outlined,
                                          size: 18.sp,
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
                                              'Direct client bookings',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              'Clients can choose available slots. Changes affect future availability, not confirmed bookings.',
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
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Save settings CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save settings',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.saveSettings(context),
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
