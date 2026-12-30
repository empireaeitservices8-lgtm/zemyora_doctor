import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/medical_registration_view_model.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class MedicalRegistrationParams {
  final String phoneNumber;

  const MedicalRegistrationParams({
    this.phoneNumber = '',
  });
}

class MedicalRegistrationScreen extends StatefulWidget {
  static const routeName = '/MedicalRegistrationScreen';

  final MedicalRegistrationParams params;

  const MedicalRegistrationScreen({
    super.key,
    this.params = const MedicalRegistrationParams(),
  });

  @override
  State<MedicalRegistrationScreen> createState() =>
      _MedicalRegistrationScreenState();
}

class _MedicalRegistrationScreenState extends State<MedicalRegistrationScreen> {
  late final MedicalRegistrationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MedicalRegistrationViewModel(
      phoneNumber: widget.params.phoneNumber,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showCouncilPicker(BuildContext context) {
    if (_viewModel.optionsError != null && !_viewModel.isLoadingOptions) {
      _viewModel.fetchOptions();
    }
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
            child: Consumer<MedicalRegistrationViewModel>(
              builder: (ctx, vm, _) {
                final councils = vm.registrationCouncils;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      child: Text(
                        'Select council',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    if (vm.isLoadingOptions && councils.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 32.h),
                        child: const CircularProgressIndicator(
                          color: Color(0xFF395644),
                        ),
                      )
                    else if (councils.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 28.h,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              vm.optionsError ?? 'No councils available',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: const Color(0xFF6B736E),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            TextButton(
                              onPressed: vm.fetchOptions,
                              child: Text(
                                'Retry',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF395644),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: councils.length,
                          itemBuilder: (itemCtx, index) {
                            final council = councils[index];
                            final isSelected = vm.selectedCouncil == council;
                            return ListTile(
                              selected: isSelected,
                              selectedTileColor: const Color(0xFFF2F6EE),
                              title: Text(
                                council,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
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
                                vm.setCouncil(council);
                                Navigator.pop(itemCtx);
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
        );
      },
    );
  }

  Future<void> _pickExpiryDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _viewModel.expiryDate ?? DateTime(now.year + 1, now.month),
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) {
      _viewModel.setExpiryDate(picked);
    }
  }

  void _showImagePreview(BuildContext context, UploadedDocument doc) {
    if (!doc.isImage || doc.path == null) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: InteractiveViewer(
                child: Image.file(File(doc.path!), fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 10.h,
              right: 10.w,
              child: GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadTile({
    required BuildContext context,
    required String title,
    required UploadedDocument? document,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    final isUploaded = document != null;
    final hasImage = document?.isImage == true && document?.path != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isUploaded
                ? const Color(0xFF395644).withValues(alpha: 0.35)
                : const Color(0xFFE5EAE4),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (hasImage)
                  GestureDetector(
                    onTap: () => _showImagePreview(context, document!),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: Image.file(
                        File(document!.path!),
                        width: 42.w,
                        height: 42.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF3EB),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      isUploaded
                          ? Icons.picture_as_pdf_outlined
                          : Icons.file_upload_outlined,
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
                        document?.name ?? 'Upload PDF or image',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight:
                              isUploaded ? FontWeight.w500 : FontWeight.w400,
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
                    child: Icon(
                      Icons.close_rounded,
                      size: 18.sp,
                      color: const Color(0xFF7B837E),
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
              GestureDetector(
                onTap: () => _showImagePreview(context, document!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.file(
                    File(document!.path!),
                    width: double.infinity,
                    height: 110.h,
                    fit: BoxFit.cover,
                  ),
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
                child: Consumer<MedicalRegistrationViewModel>(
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
                                            'Medical registration',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Step 3 of 4 • Registration details',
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

                                // Registration number
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Registration number',
                                  hint: 'Enter registration ID',
                                  controller:
                                      viewModel.registrationNumberController,
                                  borderRadius: 14.r,
                                ),

                                // Registration council
                                CustomTextField(
                                  key: ValueKey(
                                      'council_${viewModel.selectedCouncil}'),
                                  label: 'Registration council',
                                  hint: 'Select council',
                                  initialValue: viewModel.selectedCouncil,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showCouncilPicker(context),
                                  onSuffixTap: () =>
                                      _showCouncilPicker(context),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Registration validity (if applicable)
                                CustomTextField(
                                  key: ValueKey(
                                      'exp_${viewModel.formattedExpiryDate}'),
                                  label:
                                      'Registration validity (if applicable)',
                                  hint: 'Select expiry date',
                                  initialValue: viewModel.formattedExpiryDate,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _pickExpiryDate(context),
                                  onSuffixTap: () => _pickExpiryDate(context),
                                  suffixWidget: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18.sp,
                                    color: const Color(0xFF4F5A53),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Registration certificate upload
                                _buildUploadTile(
                                  context: context,
                                  title: 'Registration certificate',
                                  document: viewModel.registrationCertificate,
                                  onTap: () => viewModel.pickDocument(
                                    MedicalDocType.registrationCertificate,
                                  ),
                                  onRemove: () => viewModel.removeDocument(
                                    MedicalDocType.registrationCertificate,
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Qualification certificate upload
                                _buildUploadTile(
                                  context: context,
                                  title: 'Qualification certificate',
                                  document: viewModel.qualificationCertificate,
                                  onTap: () => viewModel.pickDocument(
                                    MedicalDocType.qualificationCertificate,
                                  ),
                                  onRemove: () => viewModel.removeDocument(
                                    MedicalDocType.qualificationCertificate,
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Confirmation card
                                GestureDetector(
                                  onTap: viewModel.toggleConfirmation,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF3E9),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(top: 2.h),
                                          child: Container(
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
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Text(
                                            'I confirm that the professional and registration details provided are accurate and valid.',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF283C30),
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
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
