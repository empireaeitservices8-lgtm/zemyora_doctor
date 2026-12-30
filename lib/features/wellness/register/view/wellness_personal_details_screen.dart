import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/register/view_model/wellness_personal_details_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessPersonalDetailsParams {
  final String countryCode;
  final String phoneNumber;
  final bool isEdit;

  const WellnessPersonalDetailsParams({
    this.countryCode = '+91',
    this.phoneNumber = '',
    this.isEdit = false,
  });
}

class WellnessPersonalDetailsScreen extends StatefulWidget {
  static const routeName = '/WellnessPersonalDetailsScreen';

  final WellnessPersonalDetailsParams params;

  const WellnessPersonalDetailsScreen({
    super.key,
    this.params = const WellnessPersonalDetailsParams(),
  });

  @override
  State<WellnessPersonalDetailsScreen> createState() =>
      _WellnessPersonalDetailsScreenState();
}

class _WellnessPersonalDetailsScreenState
    extends State<WellnessPersonalDetailsScreen> {
  late final WellnessPersonalDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessPersonalDetailsViewModel(
      countryCode: widget.params.countryCode,
      phoneNumber: widget.params.phoneNumber,
      isEdit: widget.params.isEdit,
    );
    if (widget.params.isEdit) {
      _viewModel.fetchProfile();
    }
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

  void _showLanguagesPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: _viewModel,
        child: SafeArea(
          child: Consumer<WellnessPersonalDetailsViewModel>(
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
                        'Select languages',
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
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount:
                        WellnessPersonalDetailsViewModel.languageOptions.length,
                    itemBuilder: (_, index) {
                      final lang = WellnessPersonalDetailsViewModel
                          .languageOptions[index];
                      final isSelected = vm.selectedLanguages.contains(lang);
                      return CheckboxListTile(
                        value: isSelected,
                        activeColor: const Color(0xFF395644),
                        checkColor: Colors.white,
                        tileColor: isSelected
                            ? const Color(0xFFF2F6EE)
                            : Colors.white,
                        title: Text(
                          lang,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        onChanged: (_) => vm.toggleLanguage(lang),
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
                child: Consumer<WellnessPersonalDetailsViewModel>(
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
                                            viewModel.isEdit
                                                ? 'Edit profile'
                                                : 'Create coach profile',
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
                                                ? 'Manage your personal information'
                                                : 'Step 1 of 3 • Personal details',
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

                                // Profile photograph card
                                GestureDetector(
                                  onTap: viewModel.pickProfilePhoto,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 12.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18.r),
                                      border: Border.all(
                                        color: const Color(0xFFE5EAE4),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.025),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            CircleAvatar(
                                              radius: 29.r,
                                              backgroundColor:
                                                  const Color(0xFFDFECDB),
                                              backgroundImage:
                                                  viewModel.profileImage != null
                                                      ? FileImage(
                                                          viewModel
                                                              .profileImage!,
                                                        ) as ImageProvider
                                                      : (viewModel
                                                                  .existingPhotoUrl !=
                                                              null
                                                          ? NetworkImage(
                                                              viewModel
                                                                  .existingPhotoUrl!,
                                                            )
                                                          : null),
                                              child: viewModel.profileImage ==
                                                          null &&
                                                      viewModel
                                                              .existingPhotoUrl ==
                                                          null
                                                  ? Icon(
                                                      Icons.eco_outlined,
                                                      size: 26.sp,
                                                      color: const Color(
                                                          0xFF395644),
                                                    )
                                                  : null,
                                            ),
                                            Positioned(
                                              right: -2,
                                              bottom: -2,
                                              child: Container(
                                                width: 22.w,
                                                height: 22.w,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFF395644),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: Icon(
                                                  viewModel.isEdit
                                                      ? Icons.edit_outlined
                                                      : Icons.add_rounded,
                                                  size: 13.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(width: 14.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Profile photograph',
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 3.h),
                                              Text(
                                                'Upload or change photo',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color:
                                                      const Color(0xFF707873),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (viewModel.isEdit)
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            size: 20.sp,
                                            color: const Color(0xFF5D6660),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Full name
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Full name',
                                  hint: 'Kavya Menon',
                                  controller: viewModel.fullNameController,
                                  borderRadius: 14.r,
                                ),
                                SizedBox(height: 14.h),

                                // Mobile number (verified badge)
                                Text(
                                  'Mobile number',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Container(
                                  width: double.infinity,
                                  height: 50.h,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 14.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAE4),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          viewModel.formattedMobileNumber,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 5.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE4EFE1),
                                          borderRadius:
                                              BorderRadius.circular(20.r),
                                        ),
                                        child: Text(
                                          'OTP verified',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF284233),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (viewModel.isEdit) ...[
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Your sign-in number is linked to this account.',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: const Color(0xFF7B837E),
                                    ),
                                  ),
                                ],

                                // Gender & Country row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wc_gender_${viewModel.selectedGender}'),
                                        label: 'Gender',
                                        hint: 'Female',
                                        initialValue: viewModel.selectedGender,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select gender',
                                          options:
                                              WellnessPersonalDetailsViewModel
                                                  .genderOptions,
                                          selectedValue:
                                              viewModel.selectedGender,
                                          onSelected: viewModel.setGender,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select gender',
                                          options:
                                              WellnessPersonalDetailsViewModel
                                                  .genderOptions,
                                          selectedValue:
                                              viewModel.selectedGender,
                                          onSelected: viewModel.setGender,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.chevron_right_rounded,
                                          size: 19.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wc_country_${viewModel.selectedCountry}'),
                                        label: 'Country',
                                        hint: 'India',
                                        initialValue: viewModel.selectedCountry,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select country',
                                          options:
                                              WellnessPersonalDetailsViewModel
                                                  .countryOptions,
                                          selectedValue:
                                              viewModel.selectedCountry,
                                          onSelected: viewModel.setCountry,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select country',
                                          options:
                                              WellnessPersonalDetailsViewModel
                                                  .countryOptions,
                                          selectedValue:
                                              viewModel.selectedCountry,
                                          onSelected: viewModel.setCountry,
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

                                // State & City row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wc_state_${viewModel.selectedState}'),
                                        label: 'State',
                                        hint: 'Kerala',
                                        initialValue: viewModel.selectedState,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select state',
                                          options: viewModel.availableStates,
                                          selectedValue:
                                              viewModel.selectedState,
                                          onSelected: viewModel.setStateValue,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select state',
                                          options: viewModel.availableStates,
                                          selectedValue:
                                              viewModel.selectedState,
                                          onSelected: viewModel.setStateValue,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.chevron_right_rounded,
                                          size: 19.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'City',
                                        hint: 'Kochi',
                                        controller: viewModel.cityController,
                                        borderRadius: 14.r,
                                      ),
                                    ),
                                  ],
                                ),

                                // Email (optional)
                                CustomTextField(
                                  label: 'Email (optional)',
                                  hint: 'kavya@example.com',
                                  controller: viewModel.emailController,
                                  kbType: TextInputType.emailAddress,
                                  borderRadius: 14.r,
                                ),

                                // Languages spoken
                                CustomTextField(
                                  key: ValueKey(
                                      'wc_lang_${viewModel.formattedLanguages}'),
                                  label: 'Languages spoken',
                                  hint: 'Malayalam, English',
                                  initialValue: viewModel.formattedLanguages,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showLanguagesPicker(context),
                                  onSuffixTap: () =>
                                      _showLanguagesPicker(context),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Continue CTA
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
