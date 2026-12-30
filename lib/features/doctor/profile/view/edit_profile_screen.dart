import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/profile/view_model/edit_profile_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  static const routeName = '/EditProfileScreen';

  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final EditProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EditProfileViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
          child: Consumer<EditProfileViewModel>(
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
                        'Languages spoken',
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
                    itemCount: EditProfileViewModel.availableLanguages.length,
                    itemBuilder: (_, index) {
                      final lang =
                          EditProfileViewModel.availableLanguages[index];
                      final isSelected = vm.selectedLanguages.contains(lang);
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
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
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
                child: Consumer<EditProfileViewModel>(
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
                                if (viewModel.isLoadingProfile)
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
                                            'Edit profile',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Personal and contact information',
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

                                // Centered avatar + Change profile photo
                                Center(
                                  child: Column(
                                    children: [
                                      GestureDetector(
                                        onTap: viewModel.pickProfilePhoto,
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            CircleAvatar(
                                              radius: 42.r,
                                              backgroundColor:
                                                  const Color(0xFFDFECDB),
                                              backgroundImage: viewModel
                                                          .profileImage !=
                                                      null
                                                  ? FileImage(
                                                      viewModel.profileImage!)
                                                  : (viewModel.networkPhotoUrl !=
                                                          null
                                                      ? NetworkImage(viewModel
                                                          .networkPhotoUrl!)
                                                      : const AssetImage(
                                                          'assets/images/doctor_workspace.jpg',
                                                        )) as ImageProvider,
                                            ),
                                            Positioned(
                                              right: 0,
                                              bottom: 0,
                                              child: Container(
                                                width: 26.w,
                                                height: 26.w,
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
                                                  Icons.camera_alt_outlined,
                                                  size: 13.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      GestureDetector(
                                        onTap: viewModel.pickProfilePhoto,
                                        child: Text(
                                          'Change profile photo',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF284233),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 18.h),

                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Full name',
                                  controller: viewModel.fullNameController,
                                  borderRadius: 14.r,
                                ),
                                CustomTextField(
                                  label: 'Mobile number',
                                  controller: viewModel.mobileController,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  suffixWidget: Text(
                                    'Change',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF284233),
                                    ),
                                  ),
                                  onSuffixTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Change mobile number'),
                                      ),
                                    );
                                  },
                                ),
                                CustomTextField(
                                  label: 'Email (optional)',
                                  controller: viewModel.emailController,
                                  kbType: TextInputType.emailAddress,
                                  borderRadius: 14.r,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Country',
                                        controller: viewModel.countryController,
                                        borderRadius: 14.r,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'State',
                                        controller: viewModel.stateController,
                                        borderRadius: 14.r,
                                      ),
                                    ),
                                  ],
                                ),
                                CustomTextField(
                                  label: 'City',
                                  controller: viewModel.cityController,
                                  borderRadius: 14.r,
                                ),
                                CustomTextField(
                                  key: ValueKey(
                                      'edit_lang_${viewModel.formattedLanguages}'),
                                  label: 'Languages spoken',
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

                        // Sticky bottom Save changes button
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save changes',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.saveChanges(context),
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
