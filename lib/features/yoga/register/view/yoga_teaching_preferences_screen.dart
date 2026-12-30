import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/register/view_model/yoga_teaching_preferences_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaTeachingPreferencesParams {
  final String phoneNumber;

  const YogaTeachingPreferencesParams({
    this.phoneNumber = '',
  });
}

class YogaTeachingPreferencesScreen extends StatefulWidget {
  static const routeName = '/YogaTeachingPreferencesScreen';

  final YogaTeachingPreferencesParams params;

  const YogaTeachingPreferencesScreen({
    super.key,
    this.params = const YogaTeachingPreferencesParams(),
  });

  @override
  State<YogaTeachingPreferencesScreen> createState() =>
      _YogaTeachingPreferencesScreenState();
}

class _YogaTeachingPreferencesScreenState
    extends State<YogaTeachingPreferencesScreen> {
  late final YogaTeachingPreferencesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaTeachingPreferencesViewModel(
      phoneNumber: widget.params.phoneNumber,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSinglePicker({
    required BuildContext context,
    required String title,
    required List<String> Function(YogaTeachingPreferencesViewModel vm)
        optionsSelector,
    required String? Function(YogaTeachingPreferencesViewModel vm)
        selectedSelector,
    required ValueChanged<String> onSelected,
  }) {
    if (optionsSelector(_viewModel).isEmpty && !_viewModel.isLoadingOptions) {
      _viewModel.fetchOptions();
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: _viewModel,
        child: SafeArea(
          child: Consumer<YogaTeachingPreferencesViewModel>(
            builder: (ctx, vm, _) {
              final options = optionsSelector(vm);
              final selectedValue = selectedSelector(vm);
              return Column(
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
                  if (vm.isLoadingOptions && options.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 28.h),
                      child: const CircularProgressIndicator(
                        color: Color(0xFF395644),
                      ),
                    )
                  else if (options.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        children: [
                          Text(
                            vm.optionsError ?? 'No options available.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          TextButton(
                            onPressed: vm.fetchOptions,
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: Color(0xFF395644)),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (_, index) {
                          final item = options[index];
                          final isSelected = item == selectedValue;
                          return ListTile(
                            title: Text(
                              item,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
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
              );
            },
          ),
        ),
      ),
    );
  }

  void _showMultiPicker({
    required BuildContext context,
    required String title,
    required List<String> Function(YogaTeachingPreferencesViewModel vm)
        optionsSelector,
    required List<String> Function(YogaTeachingPreferencesViewModel vm)
        selectedSelector,
    required ValueChanged<String> onToggle,
  }) {
    if (optionsSelector(_viewModel).isEmpty && !_viewModel.isLoadingOptions) {
      _viewModel.fetchOptions();
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: _viewModel,
        child: SafeArea(
          child: Consumer<YogaTeachingPreferencesViewModel>(
            builder: (ctx, vm, _) {
              final options = optionsSelector(vm);
              final selected = selectedSelector(vm);
              return Column(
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
                          title,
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
                  if (vm.isLoadingOptions && options.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 28.h),
                      child: const CircularProgressIndicator(
                        color: Color(0xFF395644),
                      ),
                    )
                  else if (options.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        children: [
                          Text(
                            vm.optionsError ?? 'No options available.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          TextButton(
                            onPressed: vm.fetchOptions,
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: Color(0xFF395644)),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (_, index) {
                          final item = options[index];
                          final isSelected = selected.contains(item);
                          return CheckboxListTile(
                            value: isSelected,
                            activeColor: const Color(0xFF395644),
                            checkColor: Colors.white,
                            tileColor: isSelected
                                ? const Color(0xFFF2F6EE)
                                : Colors.white,
                            title: Text(
                              item,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            onChanged: (_) => onToggle(item),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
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
                child: Consumer<YogaTeachingPreferencesViewModel>(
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
                                            'Teaching preferences',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Step 4 of 4 • Class preferences',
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
                                SizedBox(height: 20.h),

                                // Session categories
                                CustomTextField(
                                  key: ValueKey(
                                      'y_cat_${viewModel.formattedCategories}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Session categories',
                                  hint: 'Yoga, meditation, breathwork',
                                  initialValue: viewModel.formattedCategories,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showMultiPicker(
                                    context: context,
                                    title: 'Select session categories',
                                    optionsSelector: (vm) =>
                                        vm.sessionCategoryOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedCategories,
                                    onToggle: viewModel.toggleCategory,
                                  ),
                                  onSuffixTap: () => _showMultiPicker(
                                    context: context,
                                    title: 'Select session categories',
                                    optionsSelector: (vm) =>
                                        vm.sessionCategoryOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedCategories,
                                    onToggle: viewModel.toggleCategory,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Learner levels
                                CustomTextField(
                                  key: ValueKey(
                                      'y_lvl_${viewModel.formattedLevels}'),
                                  label: 'Learner levels',
                                  hint: 'Beginner, intermediate',
                                  initialValue: viewModel.formattedLevels,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showMultiPicker(
                                    context: context,
                                    title: 'Select learner levels',
                                    optionsSelector: (vm) =>
                                        vm.learnerLevelOptions,
                                    selectedSelector: (vm) => vm.selectedLevels,
                                    onToggle: viewModel.toggleLevel,
                                  ),
                                  onSuffixTap: () => _showMultiPicker(
                                    context: context,
                                    title: 'Select learner levels',
                                    optionsSelector: (vm) =>
                                        vm.learnerLevelOptions,
                                    selectedSelector: (vm) => vm.selectedLevels,
                                    onToggle: viewModel.toggleLevel,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Class formats
                                CustomTextField(
                                  key: ValueKey(
                                      'y_fmt_${viewModel.selectedClassFormat}'),
                                  label: 'Class formats',
                                  hint: 'Group and individual',
                                  initialValue: viewModel.selectedClassFormat,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSinglePicker(
                                    context: context,
                                    title: 'Select class format',
                                    optionsSelector: (vm) =>
                                        vm.classFormatOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedClassFormat,
                                    onSelected: viewModel.setClassFormat,
                                  ),
                                  onSuffixTap: () => _showSinglePicker(
                                    context: context,
                                    title: 'Select class format',
                                    optionsSelector: (vm) =>
                                        vm.classFormatOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedClassFormat,
                                    onSelected: viewModel.setClassFormat,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Country of teaching
                                CustomTextField(
                                  key: ValueKey(
                                      'y_cntry_${viewModel.selectedCountry}'),
                                  label: 'Country of teaching',
                                  hint: 'India',
                                  initialValue: viewModel.selectedCountry,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSinglePicker(
                                    context: context,
                                    title: 'Country of teaching',
                                    optionsSelector: (vm) => vm.countryOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedCountry,
                                    onSelected: viewModel.setCountry,
                                  ),
                                  onSuffixTap: () => _showSinglePicker(
                                    context: context,
                                    title: 'Country of teaching',
                                    optionsSelector: (vm) => vm.countryOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedCountry,
                                    onSelected: viewModel.setCountry,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.language_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Time zone
                                CustomTextField(
                                  key: ValueKey(
                                      'y_tz_${viewModel.selectedTimeZone}'),
                                  label: 'Time zone',
                                  hint: 'IST (UTC+05:30)',
                                  initialValue: viewModel.selectedTimeZone,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSinglePicker(
                                    context: context,
                                    title: 'Select time zone',
                                    optionsSelector: (vm) => vm.timeZoneOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedTimeZone,
                                    onSelected: viewModel.setTimeZone,
                                  ),
                                  onSuffixTap: () => _showSinglePicker(
                                    context: context,
                                    title: 'Select time zone',
                                    optionsSelector: (vm) => vm.timeZoneOptions,
                                    selectedSelector: (vm) =>
                                        vm.selectedTimeZone,
                                    onSelected: viewModel.setTimeZone,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.language_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Class preferences info banner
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
                                        padding: EdgeInsets.only(top: 2.h),
                                        child: Icon(
                                          Icons.calendar_today_outlined,
                                          size: 18.sp,
                                          color: const Color(0xFF283C30),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Class preferences',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              'These settings help personalise your teaching workspace. You can change them later in your profile.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFF5C6B61),
                                                height: 1.45,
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

                        // Sticky bottom Complete registration button
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Complete registration',
                            isLoading: viewModel.isLoading,
                            onPressed: () =>
                                viewModel.completeRegistration(context),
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
