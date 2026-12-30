import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/profile/view_model/consultation_settings_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class ConsultationSettingsScreen extends StatefulWidget {
  static const routeName = '/ConsultationSettingsScreen';

  const ConsultationSettingsScreen({super.key});

  @override
  State<ConsultationSettingsScreen> createState() =>
      _ConsultationSettingsScreenState();
}

class _ConsultationSettingsScreenState
    extends State<ConsultationSettingsScreen> {
  late final ConsultationSettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConsultationSettingsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // 69A_Consultation_Fees
  void _showEditFeesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => Padding(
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
              SizedBox(height: 14.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Consultation fees',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          'Set the fee for each consultation mode.',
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
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFE5EAE4), width: 1),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                        color: const Color(0xFF283C30),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _SettingsFeeCard(
                icon: Icons.videocam_outlined,
                title: 'Video consultation',
                controller: _viewModel.videoFeeController,
              ),
              SizedBox(height: 12.h),
              _SettingsFeeCard(
                icon: Icons.call_outlined,
                title: 'Audio consultation',
                controller: _viewModel.audioFeeController,
              ),
              SizedBox(height: 10.h),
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
                child: Consumer<ConsultationSettingsViewModel>(
                  builder: (btnCtx, vm, _) => ZemyoraPrimaryButton(
                    text: 'Save fees',
                    isLoading: vm.isLoading,
                    onPressed: () => vm.saveFees(ctx),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 69B_Set_Availability
  void _showAvailabilitySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: _viewModel,
        child: Consumer<ConsultationSettingsViewModel>(
          builder: (sheetCtx, vm, _) => Padding(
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
                    SizedBox(height: 14.h),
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
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Choose your recurring consultation hours.',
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
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xFFE5EAE4), width: 1),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18.sp,
                              color: const Color(0xFF283C30),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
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
                        ConsultationSettingsViewModel.dayInitials.length * 2 -
                            1,
                        (i) {
                          if (i.isOdd) return SizedBox(width: 6.w);
                          final idx = i ~/ 2;
                          final selected = vm.selectedDays[idx];
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => vm.toggleDay(idx),
                              child: Container(
                                height: 40.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF395644)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFF395644)
                                        : const Color(0xFFE5EAE4),
                                  ),
                                ),
                                child: Text(
                                  ConsultationSettingsViewModel
                                      .dayInitials[idx],
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: selected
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
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            key: ValueKey('st_${vm.formattedStartTime}'),
                            padding: EdgeInsets.zero,
                            label: 'Start time',
                            initialValue: vm.formattedStartTime,
                            readOnly: true,
                            borderRadius: 12.r,
                            onClick: () async {
                              final picked = await showTimePicker(
                                context: sheetCtx,
                                initialTime: vm.startTime,
                              );
                              if (picked != null) vm.setStartTime(picked);
                            },
                            suffixWidget: Icon(
                              Icons.access_time_rounded,
                              size: 18.sp,
                              color: const Color(0xFF4F5A53),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: CustomTextField(
                            key: ValueKey('et_${vm.formattedEndTime}'),
                            padding: EdgeInsets.zero,
                            label: 'End time',
                            initialValue: vm.formattedEndTime,
                            readOnly: true,
                            borderRadius: 12.r,
                            onClick: () async {
                              final picked = await showTimePicker(
                                context: sheetCtx,
                                initialTime: vm.endTime,
                              );
                              if (picked != null) vm.setEndTime(picked);
                            },
                            suffixWidget: Icon(
                              Icons.access_time_rounded,
                              size: 18.sp,
                              color: const Color(0xFF4F5A53),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        Expanded(
                          child: _ModePill(
                            icon: Icons.videocam_outlined,
                            label: 'Video',
                            isSelected: vm.videoEnabled,
                            onTap: vm.toggleVideo,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _ModePill(
                            icon: Icons.call_outlined,
                            label: 'Audio',
                            isSelected: vm.audioEnabled,
                            onTap: vm.toggleAudio,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Icon(
                          Icons.language_rounded,
                          size: 15.sp,
                          color: const Color(0xFF6B736E),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          vm.timezoneSummary,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraPrimaryButton(
                      text: 'Save availability',
                      isLoading: vm.isLoading,
                      onPressed: () => vm.saveAvailability(sheetCtx),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
                child: Consumer<ConsultationSettingsViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
                                if (viewModel.isLoadingSettings)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4.r),
                                      child: const LinearProgressIndicator(
                                        minHeight: 3,
                                        backgroundColor: Color(0xFFDCE5D8),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Color(0xFF395644),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Header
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
                                            'Consultation settings',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Manage your consultation preferences',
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
                                SizedBox(height: 20.h),

                                Text(
                                  'Practice configuration',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF4F5A53),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      _ConfigRow(
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        title: 'Consultation fees',
                                        subtitle: viewModel.feesSummary,
                                        onTap: () =>
                                            _showEditFeesSheet(context),
                                      ),
                                      const Divider(
                                        height: 1,
                                        indent: 58,
                                        endIndent: 14,
                                        color: Color(0xFFEDF1EC),
                                      ),
                                      _ConfigRow(
                                        icon: Icons.calendar_today_outlined,
                                        title: 'Availability',
                                        subtitle: viewModel.availabilitySummary,
                                        onTap: () =>
                                            _showAvailabilitySheet(context),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20.h),

                                Text(
                                  'Consultation preferences',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF4F5A53),
                                  ),
                                ),
                                SizedBox(height: 8.h),

                                // Accepting instant calls toggle card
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
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Accepting instant calls',
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              'Allow eligible patients to request an instant call',
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                color: const Color(0xFF7B837E),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      _GreenToggleSwitch(
                                        value: viewModel.acceptingInstantCalls,
                                        onChanged: viewModel.toggleInstantCalls,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Consultation modes card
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
                                      Text(
                                        'Consultation modes',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 12.h),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _ModePill(
                                              icon: Icons.videocam_outlined,
                                              label: 'Video',
                                              isSelected:
                                                  viewModel.videoEnabled,
                                              onTap: viewModel.toggleVideo,
                                            ),
                                          ),
                                          SizedBox(width: 10.w),
                                          Expanded(
                                            child: _ModePill(
                                              icon: Icons.call_outlined,
                                              label: 'Audio',
                                              isSelected:
                                                  viewModel.audioEnabled,
                                              onTap: viewModel.toggleAudio,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Time zone card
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
                                        width: 36.w,
                                        height: 36.w,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEEF3EB),
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                        ),
                                        child: Icon(
                                          Icons.language_rounded,
                                          size: 18.sp,
                                          color: const Color(0xFF395644),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Time zone',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            viewModel.timezoneSummary,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              color: const Color(0xFF7B837E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Save preferences button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save preferences',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.savePreferences(context),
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

class _SettingsFeeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final TextEditingController controller;

  const _SettingsFeeCard({
    required this.icon,
    required this.title,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3EB),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 19.sp, color: const Color(0xFF395644)),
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
                Text(
                  'Per consultation',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: const Color(0xFF7B837E),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 92.w,
            height: 42.h,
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
                    style: TextStyle(
                      fontSize: 14.sp,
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

class _ConfigRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ConfigRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                size: 18.sp,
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
            Icon(
              Icons.chevron_right_rounded,
              size: 19.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModePill({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF3EB),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17.sp,
              color: const Color(0xFF283C30),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
            ),
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFF395644)
                    : const Color(0xFFD2DBD0),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size: 13.sp,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _GreenToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _GreenToggleSwitch({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44.w,
        height: 26.h,
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          color: value ? const Color(0xFF395644) : const Color(0xFFD5DDD3),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20.w,
            height: 20.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
