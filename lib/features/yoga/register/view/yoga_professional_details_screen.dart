import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/register/view_model/yoga_professional_details_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaProfessionalDetailsParams {
  final String phoneNumber;

  const YogaProfessionalDetailsParams({
    this.phoneNumber = '',
  });
}

class YogaProfessionalDetailsScreen extends StatefulWidget {
  static const routeName = '/YogaProfessionalDetailsScreen';

  final YogaProfessionalDetailsParams params;

  const YogaProfessionalDetailsScreen({
    super.key,
    this.params = const YogaProfessionalDetailsParams(),
  });

  @override
  State<YogaProfessionalDetailsScreen> createState() =>
      _YogaProfessionalDetailsScreenState();
}

class _YogaProfessionalDetailsScreenState
    extends State<YogaProfessionalDetailsScreen> {
  late final YogaProfessionalDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaProfessionalDetailsViewModel(
      phoneNumber: widget.params.phoneNumber,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSelectionSheet({
    required BuildContext context,
    required String title,
    required List<String> Function(YogaProfessionalDetailsViewModel vm)
        optionsSelector,
    required String? Function(YogaProfessionalDetailsViewModel vm)
        selectedValueSelector,
    required ValueChanged<String> onSelected,
  }) {
    if (_viewModel.primaryQualificationOptions.isEmpty &&
        !_viewModel.isLoadingOptions) {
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
          child: Consumer<YogaProfessionalDetailsViewModel>(
            builder: (ctx, vm, _) {
              final options = optionsSelector(vm);
              final selectedValue = selectedValueSelector(vm);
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

  void _showSpecialisationsPicker(BuildContext context) {
    if (_viewModel.specialisationOptions.isEmpty &&
        !_viewModel.isLoadingOptions) {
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
          child: Consumer<YogaProfessionalDetailsViewModel>(
            builder: (ctx, vm, _) {
              final options = vm.specialisationOptions;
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
                          'Select specialisations',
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
                            vm.optionsError ?? 'No specialisations available.',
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
                          final spec = options[index];
                          final isSelected =
                              vm.selectedSpecialisations.contains(spec);
                          return CheckboxListTile(
                            value: isSelected,
                            activeColor: const Color(0xFF395644),
                            checkColor: Colors.white,
                            tileColor: isSelected
                                ? const Color(0xFFF2F6EE)
                                : Colors.white,
                            title: Text(
                              spec,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            onChanged: (_) => vm.toggleSpecialisation(spec),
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
                child: Consumer<YogaProfessionalDetailsViewModel>(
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
                                            'Professional details',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Step 2 of 4 • Teaching information',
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

                                // Primary qualification
                                CustomTextField(
                                  key: ValueKey(
                                      'y_pq_${viewModel.selectedPrimaryQualification}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Primary qualification',
                                  hint: 'Certified yoga instructor',
                                  initialValue:
                                      viewModel.selectedPrimaryQualification,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select primary qualification',
                                    optionsSelector: (vm) =>
                                        vm.primaryQualificationOptions,
                                    selectedValueSelector: (vm) =>
                                        vm.selectedPrimaryQualification,
                                    onSelected:
                                        viewModel.setPrimaryQualification,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select primary qualification',
                                    optionsSelector: (vm) =>
                                        vm.primaryQualificationOptions,
                                    selectedValueSelector: (vm) =>
                                        vm.selectedPrimaryQualification,
                                    onSelected:
                                        viewModel.setPrimaryQualification,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Additional qualifications (optional)
                                CustomTextField(
                                  key: ValueKey(
                                      'y_aq_${viewModel.selectedAdditionalQualification}'),
                                  label: 'Additional qualifications (optional)',
                                  hint: 'Meditation teacher training',
                                  initialValue:
                                      viewModel.selectedAdditionalQualification,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select additional qualification',
                                    optionsSelector: (vm) =>
                                        vm.additionalQualificationOptions,
                                    selectedValueSelector: (vm) =>
                                        vm.selectedAdditionalQualification,
                                    onSelected:
                                        viewModel.setAdditionalQualification,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select additional qualification',
                                    optionsSelector: (vm) =>
                                        vm.additionalQualificationOptions,
                                    selectedValueSelector: (vm) =>
                                        vm.selectedAdditionalQualification,
                                    onSelected:
                                        viewModel.setAdditionalQualification,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Specialisations
                                CustomTextField(
                                  key: ValueKey(
                                      'y_spec_${viewModel.formattedSpecialisations}'),
                                  label: 'Specialisations',
                                  hint: 'Hatha yoga, breathwork',
                                  initialValue:
                                      viewModel.formattedSpecialisations,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () =>
                                      _showSpecialisationsPicker(context),
                                  onSuffixTap: () =>
                                      _showSpecialisationsPicker(context),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Years of experience & Teaching type row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Years of experience',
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
                                            'y_tt_${viewModel.selectedTeachingType}'),
                                        label: 'Teaching type',
                                        hint: 'Independent',
                                        initialValue:
                                            viewModel.selectedTeachingType,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select teaching type',
                                          optionsSelector: (vm) =>
                                              vm.teachingTypeOptions,
                                          selectedValueSelector: (vm) =>
                                              vm.selectedTeachingType,
                                          onSelected: viewModel.setTeachingType,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select teaching type',
                                          optionsSelector: (vm) =>
                                              vm.teachingTypeOptions,
                                          selectedValueSelector: (vm) =>
                                              vm.selectedTeachingType,
                                          onSelected: viewModel.setTeachingType,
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

                                // Studio / organisation (optional)
                                CustomTextField(
                                  label: 'Studio / organisation (optional)',
                                  hint: 'Ananya Yoga Studio',
                                  controller: viewModel.studioNameController,
                                  borderRadius: 14.r,
                                ),

                                // Professional biography
                                CustomTextField(
                                  label: 'Professional biography',
                                  hint:
                                      'Yoga instructor focused on mindful movement, breathwork and accessible practice.',
                                  controller: viewModel.biographyController,
                                  minLines: 4,
                                  numberOfLines: 5,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Continue button
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Continue',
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
