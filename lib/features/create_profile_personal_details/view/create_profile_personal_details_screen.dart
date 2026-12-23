import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/create_profile_personal_details/view_model/create_profile_personal_details_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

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

  void _showLocationPicker(BuildContext context) {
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
                  'Select city and state',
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
                  itemCount: CreateProfilePersonalDetailsViewModel
                      .availableLocations.length,
                  itemBuilder: (ctx, index) {
                    final location = CreateProfilePersonalDetailsViewModel
                        .availableLocations[index];
                    final isSelected = _viewModel.selectedLocation == location;
                    return ListTile(
                      title: Text(
                        location,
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
                        _viewModel.setLocation(location);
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
                            activeColor: const Color(0xFF395644),
                            title: Text(
                              lang,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: const Color(0xFF1E2421),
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
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: ZemyoraBackgroundWidget(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Consumer<CreateProfilePersonalDetailsViewModel>(
                builder: (context, viewModel, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CreateProfileStepHeader(
                        title: 'Create profile',
                        currentStep: 1,
                        subtitle: "Let's set up your doctor account.",
                      ),
                      SizedBox(height: 18.h),
                      // Profile photo picker
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: viewModel.pickProfilePhoto,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 86.w,
                                    height: 86.w,
                                    padding: EdgeInsets.all(4.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.05),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      backgroundColor:
                                          const Color(0xFFDFECDB),
                                      backgroundImage:
                                          viewModel.profileImage != null
                                              ? FileImage(
                                                  viewModel.profileImage!)
                                              : null,
                                      child: viewModel.profileImage == null
                                          ? Icon(
                                              Icons.person_outline_rounded,
                                              size: 36.sp,
                                              color: const Color(0xFF395644),
                                            )
                                          : null,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 28.w,
                                      height: 28.w,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF395644),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.camera_alt_outlined,
                                        size: 14.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10.h),
                            GestureDetector(
                              onTap: viewModel.pickProfilePhoto,
                              child: Text(
                                'Add profile photo',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      const ZemyoraFormLabel('Full name *'),
                      ZemyoraTextField(
                        controller: viewModel.fullNameController,
                        hintText: 'Enter full name',
                        keyboardType: TextInputType.name,
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Mobile number'),
                      Container(
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: const Color(0xFFE7ECE6),
                            width: 1,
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
                            Expanded(
                              child: Text(
                                viewModel.maskedPhone,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDFECDB),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 13.sp,
                                    color: const Color(0xFF395644),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF395644),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Email (optional)'),
                      ZemyoraTextField(
                        controller: viewModel.emailController,
                        hintText: 'Enter email address',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Location *'),
                      ZemyoraDropdownField(
                        valueText: viewModel.selectedLocation,
                        hintText: 'Select city and state',
                        onTap: () => _showLocationPicker(context),
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Languages spoken *'),
                      ZemyoraDropdownField(
                        valueText: viewModel.formattedLanguages,
                        hintText: 'Select languages',
                        onTap: () => _showLanguagesPicker(context),
                      ),
                      if (viewModel.errorMessage != null) ...[
                        SizedBox(height: 12.h),
                        Text(
                          viewModel.errorMessage!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFFD64545),
                          ),
                        ),
                      ],
                      SizedBox(height: 28.h),
                      ZemyoraPrimaryButton(
                        text: 'Continue',
                        onPressed: () => viewModel.onContinue(context),
                      ),
                      SizedBox(height: 30.h),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
