import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/register/view_model/professional_details_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class CreateProfileProfessionalDetailsScreen extends StatefulWidget {
  static const routeName = '/CreateProfileProfessionalDetailsScreen';

  const CreateProfileProfessionalDetailsScreen({super.key});

  @override
  State<CreateProfileProfessionalDetailsScreen> createState() =>
      _CreateProfileProfessionalDetailsScreenState();
}

class _CreateProfileProfessionalDetailsScreenState
    extends State<CreateProfileProfessionalDetailsScreen> {
  late final CreateProfileProfessionalDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CreateProfileProfessionalDetailsViewModel();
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
                child: Consumer<CreateProfileProfessionalDetailsViewModel>(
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
                                            'Step 2 of 4 • Practice information',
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

                                // Primary qualification
                                CustomTextField(
                                  key: ValueKey(
                                      'pq_${viewModel.selectedPrimaryQualification}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Primary qualification',
                                  hint: 'BAMS',
                                  initialValue:
                                      viewModel.selectedPrimaryQualification,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select primary qualification',
                                    options:
                                        CreateProfileProfessionalDetailsViewModel
                                            .availablePrimaryQualifications,
                                    selectedValue:
                                        viewModel.selectedPrimaryQualification,
                                    onSelected:
                                        viewModel.setPrimaryQualification,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select primary qualification',
                                    options:
                                        CreateProfileProfessionalDetailsViewModel
                                            .availablePrimaryQualifications,
                                    selectedValue:
                                        viewModel.selectedPrimaryQualification,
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
                                      'aq_${viewModel.selectedAdditionalQualification}'),
                                  label: 'Additional qualifications (optional)',
                                  hint: 'MD Ayurveda',
                                  initialValue:
                                      viewModel.selectedAdditionalQualification,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select additional qualification',
                                    options:
                                        CreateProfileProfessionalDetailsViewModel
                                            .availableAdditionalQualifications,
                                    selectedValue: viewModel
                                        .selectedAdditionalQualification,
                                    onSelected:
                                        viewModel.setAdditionalQualification,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select additional qualification',
                                    options:
                                        CreateProfileProfessionalDetailsViewModel
                                            .availableAdditionalQualifications,
                                    selectedValue: viewModel
                                        .selectedAdditionalQualification,
                                    onSelected:
                                        viewModel.setAdditionalQualification,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Specialisation
                                CustomTextField(
                                  key: ValueKey(
                                      'spec_${viewModel.selectedSpecialisation}'),
                                  label: 'Specialisation',
                                  hint: 'Ayurveda physician',
                                  initialValue:
                                      viewModel.selectedSpecialisation,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select specialisation',
                                    options:
                                        CreateProfileProfessionalDetailsViewModel
                                            .availableSpecialisations,
                                    selectedValue:
                                        viewModel.selectedSpecialisation,
                                    onSelected: viewModel.setSpecialisation,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select specialisation',
                                    options:
                                        CreateProfileProfessionalDetailsViewModel
                                            .availableSpecialisations,
                                    selectedValue:
                                        viewModel.selectedSpecialisation,
                                    onSelected: viewModel.setSpecialisation,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Years of experience & Practice type row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Years of experience',
                                        hint: '12 years',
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
                                            'pt_${viewModel.selectedPracticeType}'),
                                        label: 'Practice type',
                                        hint: 'Clinic',
                                        initialValue:
                                            viewModel.selectedPracticeType,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select practice type',
                                          options:
                                              CreateProfileProfessionalDetailsViewModel
                                                  .availablePracticeTypes,
                                          selectedValue:
                                              viewModel.selectedPracticeType,
                                          onSelected: viewModel.setPracticeType,
                                        ),
                                        onSuffixTap: () => _showSelectionSheet(
                                          context: context,
                                          title: 'Select practice type',
                                          options:
                                              CreateProfileProfessionalDetailsViewModel
                                                  .availablePracticeTypes,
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

                                // Clinic / hospital name
                                CustomTextField(
                                  label: 'Clinic / hospital name',
                                  hint: 'Zemyora Ayurveda Clinic',
                                  controller: viewModel.clinicNameController,
                                  borderRadius: 14.r,
                                ),

                                // Professional biography
                                CustomTextField(
                                  label: 'Professional biography',
                                  hint:
                                      'Ayurveda physician focused on personalised care and wellness.',
                                  controller: viewModel.biographyController,
                                  minLines: 4,
                                  numberOfLines: 5,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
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
