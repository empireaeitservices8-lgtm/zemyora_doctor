import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/features/wellness/register/view_model/wellness_coaching_credentials_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessCoachingCredentialsParams {
  final String phoneNumber;
  final bool isEdit;

  const WellnessCoachingCredentialsParams({
    this.phoneNumber = '',
    this.isEdit = false,
  });
}

class WellnessCoachingCredentialsScreen extends StatefulWidget {
  static const routeName = '/WellnessCoachingCredentialsScreen';

  final WellnessCoachingCredentialsParams params;

  const WellnessCoachingCredentialsScreen({
    super.key,
    this.params = const WellnessCoachingCredentialsParams(),
  });

  @override
  State<WellnessCoachingCredentialsScreen> createState() =>
      _WellnessCoachingCredentialsScreenState();
}

class _WellnessCoachingCredentialsScreenState
    extends State<WellnessCoachingCredentialsScreen> {
  late final WellnessCoachingCredentialsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessCoachingCredentialsViewModel(
      phoneNumber: widget.params.phoneNumber,
      isEdit: widget.params.isEdit,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showYearPicker(BuildContext context) {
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
                'Year of completion',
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
                itemCount: _viewModel.yearOptions.length,
                itemBuilder: (ctx, index) {
                  final year = _viewModel.yearOptions[index];
                  final isSelected = year == _viewModel.selectedYear;
                  return ListTile(
                    title: Text(
                      year,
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
                      _viewModel.setYear(year);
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

  Widget _buildUploadCard({
    required String title,
    required UploadedDocument? document,
    required VoidCallback onPick,
    required VoidCallback onRemove,
  }) {
    final isUploaded = document != null;
    final hasImage = document?.isImage == true && document?.path != null;

    return GestureDetector(
      onTap: onPick,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                isUploaded ? const Color(0xFF395644) : const Color(0xFFE5EAE4),
            width: isUploaded ? 1.2 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF3EB),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    isUploaded
                        ? Icons.check_circle_outline_rounded
                        : Icons.upload_rounded,
                    size: 20.sp,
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
                        isUploaded ? document.name : 'Upload PDF or image',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: isUploaded
                              ? const Color(0xFF395644)
                              : const Color(0xFF7B837E),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isUploaded)
                  GestureDetector(
                    onTap: onRemove,
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                        color: const Color(0xFF7B837E),
                      ),
                    ),
                  )
                else if (widget.params.isEdit)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF2E8),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Upload',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF284233),
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19.sp,
                    color: const Color(0xFF5D6660),
                  ),
              ],
            ),
            if (hasImage) ...[
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Image.file(
                  File(document!.path!),
                  width: double.infinity,
                  height: 110.h,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ],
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
                child: Consumer<WellnessCoachingCredentialsViewModel>(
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
                                            'Coaching credentials',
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
                                                ? 'Manage training and supporting documents'
                                                : 'Step 3 of 3 • Training and scope',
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

                                // Certificate name
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Certificate name',
                                  hint: 'Wellness coaching certificate',
                                  controller:
                                      viewModel.certificateNameController,
                                  borderRadius: 14.r,
                                ),

                                // Issuing organisation
                                CustomTextField(
                                  label: 'Issuing organisation',
                                  hint: 'Enter institute name',
                                  controller: viewModel.issuingOrgController,
                                  borderRadius: 14.r,
                                ),

                                // Year of completion
                                CustomTextField(
                                  key: ValueKey(
                                      'wcc_yr_${viewModel.selectedYear}'),
                                  label: 'Year of completion',
                                  hint: 'Select year',
                                  initialValue: viewModel.selectedYear,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showYearPicker(context),
                                  onSuffixTap: () => _showYearPicker(context),
                                  suffixWidget: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Coaching certificate upload
                                _buildUploadCard(
                                  title: 'Coaching certificate',
                                  document: viewModel.coachingCertificate,
                                  onPick: viewModel.pickCoachingCertificate,
                                  onRemove: viewModel.removeCoachingCertificate,
                                ),
                                SizedBox(height: 12.h),

                                // Additional training upload
                                _buildUploadCard(
                                  title: 'Additional training (optional)',
                                  document: viewModel.additionalTraining,
                                  onPick: viewModel.pickAdditionalTraining,
                                  onRemove: viewModel.removeAdditionalTraining,
                                ),
                                SizedBox(height: 14.h),

                                // Non-clinical coaching scope banner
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
                                        padding: EdgeInsets.only(top: 1.h),
                                        child: Icon(
                                          Icons.eco_outlined,
                                          size: 19.sp,
                                          color: const Color(0xFF283C30),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Non-clinical coaching',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              viewModel.isEdit
                                                  ? 'Coaching credentials support wellness guidance only, not medical diagnosis, treatment or prescribing.'
                                                  : 'Coaches support wellbeing and habits, not medical diagnosis, treatment or prescribing. Medical concerns should be referred to a qualified clinician.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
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
                                if (!viewModel.isEdit) ...[
                                  SizedBox(height: 12.h),

                                  // Confirmation checkbox card
                                  GestureDetector(
                                    onTap: viewModel.toggleConfirmation,
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(14.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        border: Border.all(
                                          color: const Color(0xFFE5EAE4),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 22.w,
                                            height: 22.w,
                                            decoration: BoxDecoration(
                                              color: viewModel.isConfirmed
                                                  ? const Color(0xFF395644)
                                                  : Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                              border: Border.all(
                                                color: viewModel.isConfirmed
                                                    ? const Color(0xFF395644)
                                                    : const Color(0xFF4F5A53),
                                                width: 1.4,
                                              ),
                                            ),
                                            child: viewModel.isConfirmed
                                                ? Icon(
                                                    Icons.check_rounded,
                                                    size: 15.sp,
                                                    color: Colors.white,
                                                  )
                                                : null,
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Text(
                                              'I confirm my details are accurate and agree to the non-clinical coaching scope.',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: const Color(0xFF1E2421),
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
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
                                ? 'Save credentials'
                                : 'Create coach profile',
                            isLoading: viewModel.isLoading,
                            onPressed: () =>
                                viewModel.createCoachProfile(context),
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
