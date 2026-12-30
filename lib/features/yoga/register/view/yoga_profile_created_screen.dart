import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/register/view_model/yoga_profile_created_view_model.dart';
import 'package:zemyora_doctor/widgets/animated_success_emblem.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_logo_widget.dart';

class YogaProfileCreatedParams {
  final String phoneNumber;
  final String timezone;

  const YogaProfileCreatedParams({
    this.phoneNumber = '',
    this.timezone = 'IST (UTC+05:30)',
  });
}

class YogaProfileCreatedScreen extends StatefulWidget {
  static const routeName = '/YogaProfileCreatedScreen';

  final YogaProfileCreatedParams params;

  const YogaProfileCreatedScreen({
    super.key,
    this.params = const YogaProfileCreatedParams(),
  });

  @override
  State<YogaProfileCreatedScreen> createState() =>
      _YogaProfileCreatedScreenState();
}

class _YogaProfileCreatedScreenState extends State<YogaProfileCreatedScreen> {
  late final YogaProfileCreatedViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaProfileCreatedViewModel(
      phoneNumber: widget.params.phoneNumber,
      timezone: widget.params.timezone,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showOptionPicker({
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

  void _showClassFeesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            10.h,
            20.w,
            MediaQuery.of(ctx).viewInsets.bottom + 24.h,
          ),
          child: SafeArea(
            top: false,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Class fees',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Set your default price per session.',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 38.w,
                        height: 38.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE5EAE4),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 19.sp,
                          color: const Color(0xFF283C30),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                _YogaFeeCard(
                  icon: Icons.groups_outlined,
                  title: 'Group class',
                  subtitle: 'Per learner / session',
                  controller: _viewModel.groupFeeController,
                ),
                SizedBox(height: 12.h),
                _YogaFeeCard(
                  icon: Icons.person_outline_rounded,
                  title: 'Individual class',
                  subtitle: 'Per learner / session',
                  controller: _viewModel.individualFeeController,
                ),
                SizedBox(height: 12.h),
                Text(
                  'Currency: INR (₹)',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: const Color(0xFF6B736E),
                  ),
                ),
                SizedBox(height: 16.h),
                ChangeNotifierProvider.value(
                  value: _viewModel,
                  child: Consumer<YogaProfileCreatedViewModel>(
                    builder: (_, vm, __) => ZemyoraPrimaryButton(
                      text: 'Save fees',
                      isLoading: vm.isLoading,
                      onPressed: () => vm.saveFees(ctx),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAvailabilitySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: _viewModel,
          child: Consumer<YogaProfileCreatedViewModel>(
            builder: (sheetCtx, vm, _) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20.w,
                  10.h,
                  20.w,
                  MediaQuery.of(sheetCtx).viewInsets.bottom + 24.h,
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Set availability',
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Choose your recurring teaching hours.',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: const Color(0xFF6B736E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(sheetCtx),
                              child: Container(
                                width: 38.w,
                                height: 38.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 19.sp,
                                  color: const Color(0xFF283C30),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),

                        // Working days
                        Text(
                          'Working days',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: List.generate(
                            YogaProfileCreatedViewModel.dayInitials.length * 2 -
                                1,
                            (i) {
                              if (i.isOdd) return SizedBox(width: 6.w);
                              final index = i ~/ 2;
                              final isSelected = vm.selectedDays[index];
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => vm.toggleDay(index),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    height: 42.h,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF395644)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(11.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF395644)
                                            : const Color(0xFFE5EAE4),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      YogaProfileCreatedViewModel
                                          .dayInitials[index],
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
                        SizedBox(height: 16.h),

                        // Start & End time
                        Row(
                          children: [
                            Expanded(
                              child: _SheetBoxField(
                                label: 'Start time',
                                value: vm.formattedStartTime,
                                icon: Icons.access_time_rounded,
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: sheetCtx,
                                    initialTime: vm.startTime,
                                  );
                                  if (picked != null) vm.setStartTime(picked);
                                },
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _SheetBoxField(
                                label: 'End time',
                                value: vm.formattedEndTime,
                                icon: Icons.access_time_rounded,
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: sheetCtx,
                                    initialTime: vm.endTime,
                                  );
                                  if (picked != null) vm.setEndTime(picked);
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),

                        // Duration & Buffer
                        Row(
                          children: [
                            Expanded(
                              child: _SheetBoxField(
                                label: 'Default class duration',
                                value: vm.classDuration,
                                icon: Icons.chevron_right_rounded,
                                onTap: () => _showOptionPicker(
                                  context: sheetCtx,
                                  title: 'Default class duration',
                                  options: YogaProfileCreatedViewModel
                                      .classDurationOptions,
                                  selectedValue: vm.classDuration,
                                  onSelected: vm.setClassDuration,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _SheetBoxField(
                                label: 'Break between classes',
                                value: vm.bufferBetweenClasses,
                                icon: Icons.chevron_right_rounded,
                                onTap: () => _showOptionPicker(
                                  context: sheetCtx,
                                  title: 'Break between classes',
                                  options:
                                      YogaProfileCreatedViewModel.bufferOptions,
                                  selectedValue: vm.bufferBetweenClasses,
                                  onSelected: vm.setBufferBetweenClasses,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),

                        // Class formats
                        Text(
                          'Class formats',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            Expanded(
                              child: _FormatToggleChip(
                                icon: Icons.groups_outlined,
                                label: 'Group',
                                isSelected: vm.groupEnabled,
                                onTap: vm.toggleGroupFormat,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _FormatToggleChip(
                                icon: Icons.person_outline_rounded,
                                label: 'Individual',
                                isSelected: vm.individualEnabled,
                                onTap: vm.toggleIndividualFormat,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),

                        // Timezone row
                        Row(
                          children: [
                            Icon(
                              Icons.language_rounded,
                              size: 15.sp,
                              color: const Color(0xFF6B736E),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'India • IST (UTC+05:30)',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: const Color(0xFF6B736E),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),

                        ZemyoraPrimaryButton(
                          text: 'Save availability',
                          isLoading: vm.isLoading,
                          onPressed: () => vm.saveAvailability(sheetCtx),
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
                child: Consumer<YogaProfileCreatedViewModel>(
                  builder: (context, viewModel, _) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  SizedBox(height: 30.h),
                                  const ZemyoraLogoWidget(
                                    size: 68,
                                    color: Color(0xFFB58E4E),
                                  ),
                                  SizedBox(height: 24.h),

                                  // Animated success checkmark emblem
                                  const AnimatedSuccessEmblem(size: 108),
                                  SizedBox(height: 20.h),

                                  Text(
                                    'Profile created\nsuccessfully!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
                                      height: 1.25,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    'Welcome to Zemyora Instructor. Complete your teaching setup by setting class fees, working hours and availability.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF6B736E),
                                      height: 1.5,
                                    ),
                                  ),
                                  SizedBox(height: 30.h),

                                  // Class fees card
                                  _YogaSetupCard(
                                    icon: Icons.account_balance_wallet_outlined,
                                    title: 'Class fees',
                                    subtitle: viewModel.feesSubtitle,
                                    isCompleted: viewModel.feesSaved,
                                    onTap: () => _showClassFeesSheet(context),
                                  ),
                                  SizedBox(height: 12.h),

                                  // Availability card
                                  _YogaSetupCard(
                                    icon: Icons.calendar_today_outlined,
                                    title: 'Availability',
                                    subtitle: viewModel.availabilitySubtitle,
                                    isCompleted: viewModel.availabilitySaved,
                                    onTap: () =>
                                        _showAvailabilitySheet(context),
                                  ),
                                  SizedBox(height: 20.h),
                                ],
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            child: viewModel.isSetupComplete
                                ? Padding(
                                    key: const ValueKey('continue_btn'),
                                    padding: EdgeInsets.only(
                                      top: 10.h,
                                      bottom: 18.h,
                                    ),
                                    child: ZemyoraPrimaryButton(
                                      text: 'Continue',
                                      onPressed: () =>
                                          viewModel.onContinue(context),
                                    ),
                                  )
                                : SizedBox(
                                    key: const ValueKey('continue_hidden'),
                                    height: 18.h,
                                  ),
                          ),
                        ],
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

class _YogaSetupCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isCompleted;
  final VoidCallback onTap;

  const _YogaSetupCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isCompleted = false,
    required this.onTap,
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
          border: Border.all(
            color:
                isCompleted ? const Color(0xFF395644) : const Color(0xFFE5EAE4),
            width: isCompleted ? 1.2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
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
              child: Icon(
                icon,
                size: 20.sp,
                color: const Color(0xFF395644),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            if (isCompleted)
              Container(
                width: 24.w,
                height: 24.w,
                decoration: const BoxDecoration(
                  color: Color(0xFF395644),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 15.sp,
                  color: Colors.white,
                ),
              )
            else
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

class _YogaFeeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final TextEditingController controller;

  const _YogaFeeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                    fontSize: 11.sp,
                    color: const Color(0xFF7B837E),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 98.w,
            height: 44.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3EC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFDCE1D8), width: 1),
            ),
            child: Row(
              children: [
                Text(
                  '₹',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF4F5A53),
                  ),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    cursorColor: const Color(0xFF395644),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    style: TextStyle(
                      fontSize: 14.5.sp,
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetBoxField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _SheetBoxField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E2421),
          ),
        ),
        SizedBox(height: 6.h),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 46.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                ),
                Icon(icon, size: 17.sp, color: const Color(0xFF5D6660)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FormatToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FormatToggleChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 46.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECF2E7) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color:
                isSelected ? const Color(0xFF395644) : const Color(0xFFE5EAE4),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18.sp, color: const Color(0xFF283C30)),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E2421),
                ),
              ),
            ),
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF395644)
                    : const Color(0xFFE5EAE4),
                shape: BoxShape.circle,
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded, size: 13.sp, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
