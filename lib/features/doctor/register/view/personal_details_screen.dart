import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/personal_details_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class CreateProfilePersonalDetailsParams {
  final String countryCode;
  final String phoneNumber;

  const CreateProfilePersonalDetailsParams({
    this.countryCode = '+91',
    this.phoneNumber = '',
  });
}

class CreateProfilePersonalDetailsScreen extends StatefulWidget {
  static const routeName = '/CreateProfilePersonalDetailsScreen';

  final CreateProfilePersonalDetailsParams params;

  const CreateProfilePersonalDetailsScreen({
    super.key,
    this.params = const CreateProfilePersonalDetailsParams(),
  });

  @override
  State<CreateProfilePersonalDetailsScreen> createState() =>
      _CreateProfilePersonalDetailsScreenState();
}

class _CreateProfilePersonalDetailsScreenState
    extends State<CreateProfilePersonalDetailsScreen> {
  late final CreateProfilePersonalDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CreateProfilePersonalDetailsViewModel(
      countryCode: widget.params.countryCode,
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
      builder: (_) {
        return SafeArea(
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
                    final isSelected = selectedValue == item;
                    return ListTile(
                      selected: isSelected,
                      selectedTileColor: const Color(0xFFF2F6EE),
                      title: Text(
                        item,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected
                              ? const Color(0xFF284233)
                              : const Color(0xFF1E2421),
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
        );
      },
    );
  }

  void _showLanguagesPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) {
        return ChangeNotifierProvider.value(
          value: _viewModel,
          child: SafeArea(
            child: Consumer<CreateProfilePersonalDetailsViewModel>(
              builder: (ctx, vm, _) {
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
                        itemCount: CreateProfilePersonalDetailsViewModel
                            .availableLanguages.length,
                        itemBuilder: (_, index) {
                          final lang = CreateProfilePersonalDetailsViewModel
                              .availableLanguages[index];
                          final isSelected =
                              vm.selectedLanguages.contains(lang);
                          return CheckboxListTile(
                            value: isSelected,
                            selected: isSelected,
                            selectedTileColor: const Color(0xFFF2F6EE),
                            activeColor: const Color(0xFF395644),
                            checkColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFF8C968F),
                              width: 1.5,
                            ),
                            checkboxShape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            title: Text(
                              lang,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: isSelected
                                    ? const Color(0xFF284233)
                                    : const Color(0xFF1E2421),
                              ),
                            ),
                            onChanged: (_) => vm.toggleLanguage(lang),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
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
          resizeToAvoidBottomInset: true,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Seamless top-left sage wash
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
                child: Consumer<CreateProfilePersonalDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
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
                                            'Create profile',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Step 1 of 4 • Personal details',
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
                                              backgroundImage: viewModel
                                                          .profileImage !=
                                                      null
                                                  ? FileImage(
                                                      viewModel.profileImage!)
                                                  : const AssetImage(
                                                      'assets/images/doctor_workspace.jpg',
                                                    ) as ImageProvider,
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
                                                  Icons.add_rounded,
                                                  size: 14.sp,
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
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Full name
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Full name',
                                  hint: 'Dr. Meera',
                                  controller: viewModel.fullNameController,
                                  kbType: TextInputType.name,
                                  borderRadius: 14.r,
                                ),

                                // Mobile number with OTP verified badge
                                CustomTextField(
                                  label: 'Mobile number',
                                  initialValue: viewModel.formattedPhone,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  suffixWidget: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 5.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDFECDB),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Text(
                                      'OTP verified',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF284233),
                                      ),
                                    ),
                                  ),
                                ),

                                // Gender & Country row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'gender_${viewModel.selectedGender}'),
                                        label: 'Gender',
                                        hint: 'Female',
                                        initialValue: viewModel.selectedGender,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select gender',
                                          options:
                                              CreateProfilePersonalDetailsViewModel
                                                  .availableGenders,
                                          selectedValue:
                                              viewModel.selectedGender,
                                          onSelected: viewModel.setGender,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select gender',
                                          options:
                                              CreateProfilePersonalDetailsViewModel
                                                  .availableGenders,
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
                                            'country_${viewModel.selectedCountry}'),
                                        label: 'Country',
                                        hint: 'India',
                                        initialValue: viewModel.selectedCountry,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select country',
                                          options:
                                              CreateProfilePersonalDetailsViewModel
                                                  .availableCountries,
                                          selectedValue:
                                              viewModel.selectedCountry,
                                          onSelected: viewModel.setCountry,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select country',
                                          options:
                                              CreateProfilePersonalDetailsViewModel
                                                  .availableCountries,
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
                                            'state_${viewModel.selectedState}'),
                                        label: 'State',
                                        hint: 'Kerala',
                                        initialValue: viewModel.selectedState,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select state',
                                          options:
                                              CreateProfilePersonalDetailsViewModel
                                                  .availableStates,
                                          selectedValue:
                                              viewModel.selectedState,
                                          onSelected: viewModel.setStateName,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select state',
                                          options:
                                              CreateProfilePersonalDetailsViewModel
                                                  .availableStates,
                                          selectedValue:
                                              viewModel.selectedState,
                                          onSelected: viewModel.setStateName,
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

                                // Email
                                CustomTextField(
                                  label: 'Email',
                                  hint: 'meera@example.com',
                                  controller: viewModel.emailController,
                                  kbType: TextInputType.emailAddress,
                                  borderRadius: 14.r,
                                ),

                                // Languages spoken
                                CustomTextField(
                                  key: ValueKey(
                                      'lang_${viewModel.formattedLanguages}'),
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
