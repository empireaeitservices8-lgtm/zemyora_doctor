import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/register/view_model/wellness_coaching_details_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessCoachingDetailsParams {
  final String phoneNumber;
  final bool isEdit;

  const WellnessCoachingDetailsParams({
    this.phoneNumber = '',
    this.isEdit = false,
  });
}

class WellnessCoachingDetailsScreen extends StatefulWidget {
  static const routeName = '/WellnessCoachingDetailsScreen';

  final WellnessCoachingDetailsParams params;

  const WellnessCoachingDetailsScreen({
    super.key,
    this.params = const WellnessCoachingDetailsParams(),
  });

  @override
  State<WellnessCoachingDetailsScreen> createState() =>
      _WellnessCoachingDetailsScreenState();
}

class _WellnessCoachingDetailsScreenState
    extends State<WellnessCoachingDetailsScreen> {
  late final WellnessCoachingDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessCoachingDetailsViewModel(
      phoneNumber: widget.params.phoneNumber,
      isEdit: widget.params.isEdit,
    );
    _viewModel.fetchStep2Options();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSelectionSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String? selectedValue,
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

  void _showFocusAreasPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: _viewModel,
        child: SafeArea(
          child: Consumer<WellnessCoachingDetailsViewModel>(
            builder: (ctx, vm, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 14.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Wellness focus areas',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF395644),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: vm.focusAreaOptions.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Center(
                            child: vm.isOptionsLoading
                                ? const CircularProgressIndicator(
                                    color: Color(0xFF395644),
                                  )
                                : Text(
                                    'No options available',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: const Color(0xFF6B736E),
                                    ),
                                  ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: vm.focusAreaOptions.length,
                          itemBuilder: (_, index) {
                            final area = vm.focusAreaOptions[index];
                            final isSelected =
                                vm.selectedFocusAreas.contains(area);
                            return CheckboxListTile(
                              value: isSelected,
                              activeColor: const Color(0xFF395644),
                              checkColor: Colors.white,
                              tileColor: isSelected
                                  ? const Color(0xFFF2F6EE)
                                  : Colors.white,
                              title: Text(
                                area,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              onChanged: (_) => vm.toggleFocusArea(area),
                            );
                          },
                        ),
                ),
              ],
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
                child: Consumer<WellnessCoachingDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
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
                                            'Coaching details',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            viewModel.isEdit
                                                ? 'Manage your professional information'
                                                : 'Step 2 of 3 • Professional information',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 18.h),

                                // Wellness focus areas
                                CustomTextField(
                                  key: ValueKey(
                                      'wc_focus_${viewModel.formattedFocusAreas}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Wellness focus areas',
                                  hint: 'Lifestyle habits, stress management',
                                  initialValue: viewModel.formattedFocusAreas,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showFocusAreasPicker(context),
                                  onSuffixTap: () =>
                                      _showFocusAreasPicker(context),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Coaching qualification
                                CustomTextField(
                                  key: ValueKey(
                                      'wc_qual_${viewModel.selectedQualification}'),
                                  label: 'Coaching qualification',
                                  hint: 'Wellness coaching certificate',
                                  initialValue:
                                      viewModel.selectedQualification,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Coaching qualification',
                                    options:
                                        viewModel.coachingQualificationOptions,
                                    selectedValue:
                                        viewModel.selectedQualification,
                                    onSelected: viewModel.setQualification,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Coaching qualification',
                                    options:
                                        viewModel.coachingQualificationOptions,
                                    selectedValue:
                                        viewModel.selectedQualification,
                                    onSelected: viewModel.setQualification,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Experience & Practice type row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Experience',
                                        hint: '5 years',
                                        controller:
                                            viewModel.experienceController,
                                        kbType: TextInputType.number,
                                        borderRadius: 14.r,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(2),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wc_pt_${viewModel.selectedPracticeType}'),
                                        label: 'Practice type',
                                        hint: 'Independent',
                                        initialValue:
                                            viewModel.selectedPracticeType,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Practice type',
                                          options:
                                              viewModel.practiceTypeOptions,
                                          selectedValue:
                                              viewModel.selectedPracticeType,
                                          onSelected: viewModel.setPracticeType,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Practice type',
                                          options:
                                              viewModel.practiceTypeOptions,
                                          selectedValue:
                                              viewModel.selectedPracticeType,
                                          onSelected: viewModel.setPracticeType,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.chevron_right_rounded,
                                          size: 19.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // Organisation (optional)
                                CustomTextField(
                                  label: 'Organisation (optional)',
                                  hint: 'Enter organisation name',
                                  controller: viewModel.organisationController,
                                  borderRadius: 14.r,
                                ),

                                // Session formats
                                CustomTextField(
                                  key: ValueKey(
                                      'wc_fmt_${viewModel.selectedSessionFormat}'),
                                  label: 'Session formats',
                                  hint: 'Individual and group',
                                  initialValue: viewModel.selectedSessionFormat,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Session formats',
                                    options: viewModel.sessionFormatOptions,
                                    selectedValue:
                                        viewModel.selectedSessionFormat,
                                    onSelected: viewModel.setSessionFormat,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Session formats',
                                    options: viewModel.sessionFormatOptions,
                                    selectedValue:
                                        viewModel.selectedSessionFormat,
                                    onSelected: viewModel.setSessionFormat,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Professional biography
                                CustomTextField(
                                  label: 'Professional biography',
                                  hint:
                                      'I help clients build everyday wellness habits and establish sustainable routines.',
                                  controller: viewModel.biographyController,
                                  minLines: 3,
                                  numberOfLines: 4,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: viewModel.isEdit
                                ? 'Save changes'
                                : 'Continue',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.onContinue(context),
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
