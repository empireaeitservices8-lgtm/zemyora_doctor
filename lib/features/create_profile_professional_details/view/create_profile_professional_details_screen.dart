import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/create_profile_professional_details/view_model/create_profile_professional_details_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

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
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: ZemyoraBackgroundWidget(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Consumer<CreateProfileProfessionalDetailsViewModel>(
                builder: (context, viewModel, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CreateProfileStepHeader(
                        title: 'Professional details',
                        currentStep: 2,
                        subtitle:
                            'Add your qualifications and practice information.',
                      ),
                      SizedBox(height: 20.h),
                      const ZemyoraFormLabel('Qualification *'),
                      ZemyoraDropdownField(
                        valueText: viewModel.selectedQualification,
                        hintText: 'Select qualification',
                        onTap: () => _showSelectionSheet(
                          context: context,
                          title: 'Select qualification',
                          options: CreateProfileProfessionalDetailsViewModel
                              .availableQualifications,
                          selectedValue: viewModel.selectedQualification,
                          onSelected: viewModel.setQualification,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Specialization *'),
                      ZemyoraDropdownField(
                        valueText: viewModel.selectedSpecialization,
                        hintText: 'Select specialization',
                        onTap: () => _showSelectionSheet(
                          context: context,
                          title: 'Select specialization',
                          options: CreateProfileProfessionalDetailsViewModel
                              .availableSpecializations,
                          selectedValue: viewModel.selectedSpecialization,
                          onSelected: viewModel.setSpecialization,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Registration number *'),
                      ZemyoraTextField(
                        controller: viewModel.registrationNumberController,
                        hintText: 'Enter registration number',
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel(
                        'Registering council / authority *',
                      ),
                      ZemyoraTextField(
                        controller: viewModel.councilController,
                        hintText: 'Enter council or authority',
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Years of experience *'),
                      ZemyoraTextField(
                        controller: viewModel.experienceController,
                        hintText: 'Enter years of experience',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraFormLabel('Consultation fee (₹)'),
                      ZemyoraTextField(
                        controller: viewModel.consultationFeeController,
                        hintText: 'Enter fee',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      SizedBox(height: 18.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDFECDB).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 22.sp,
                              color: const Color(0xFF395644),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Professional details help verify your profile.',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF283C30),
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    'You can update your profile later.',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF53675B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
