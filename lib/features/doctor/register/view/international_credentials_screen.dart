import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/international_credentials_view_model.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class InternationalCredentialsParams {
  final String phoneNumber;

  const InternationalCredentialsParams({
    this.phoneNumber = '',
  });
}

class InternationalCredentialsScreen extends StatefulWidget {
  static const routeName = '/InternationalCredentialsScreen';

  final InternationalCredentialsParams params;

  const InternationalCredentialsScreen({
    super.key,
    this.params = const InternationalCredentialsParams(),
  });

  @override
  State<InternationalCredentialsScreen> createState() =>
      _InternationalCredentialsScreenState();
}

class _InternationalCredentialsScreenState
    extends State<InternationalCredentialsScreen> {
  late final InternationalCredentialsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = InternationalCredentialsViewModel(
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
    required List<String> Function(InternationalCredentialsViewModel vm)
        optionsSelector,
    required String? Function(InternationalCredentialsViewModel vm)
        selectedValueSelector,
    required ValueChanged<String> onSelected,
  }) {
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
            child: Consumer<InternationalCredentialsViewModel>(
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
                        padding: EdgeInsets.symmetric(vertical: 32.h),
                        child: const CircularProgressIndicator(
                          color: Color(0xFF395644),
                        ),
                      )
                    else if (options.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 28.h,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              vm.optionsError ?? 'No options available',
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
                          itemCount: options.length,
                          itemBuilder: (itemCtx, index) {
                            final item = options[index];
                            final isSelected = selectedValue == item;
                            return ListTile(
                              selected: isSelected,
                              selectedTileColor: const Color(0xFFF2F6EE),
                              title: Text(
                                item,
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
                              trailing: isSelected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Color(0xFF395644),
                                    )
                                  : null,
                              onTap: () {
                                onSelected(item);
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
                child: Consumer<InternationalCredentialsViewModel>(
                  builder: (context, viewModel, _) {
                    final doc = viewModel.supportingDocument;
                    final isUploaded = doc != null;
                    final hasImage = doc?.isImage == true && doc?.path != null;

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
                                            'International credentials',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Step 4 of 4 • Optional',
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

                                // Country of practice
                                CustomTextField(
                                  key: ValueKey(
                                      'cop_${viewModel.countryOfPractice}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Country of practice',
                                  initialValue: viewModel.countryOfPractice,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select country of practice',
                                    optionsSelector: (vm) =>
                                        vm.countriesOfPractice,
                                    selectedValueSelector: (vm) =>
                                        vm.countryOfPractice,
                                    onSelected: viewModel.setCountryOfPractice,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select country of practice',
                                    optionsSelector: (vm) =>
                                        vm.countriesOfPractice,
                                    selectedValueSelector: (vm) =>
                                        vm.countryOfPractice,
                                    onSelected: viewModel.setCountryOfPractice,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.language_rounded,
                                    size: 20.sp,
                                    color: const Color(0xFF4F5A53),
                                  ),
                                ),

                                // Additional authorised jurisdiction
                                CustomTextField(
                                  key: ValueKey(
                                      'jur_${viewModel.selectedJurisdiction}'),
                                  label: 'Additional authorised jurisdiction',
                                  hint: 'Select jurisdiction',
                                  initialValue: viewModel.selectedJurisdiction,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select jurisdiction',
                                    optionsSelector: (vm) =>
                                        vm.additionalJurisdictions,
                                    selectedValueSelector: (vm) =>
                                        vm.selectedJurisdiction,
                                    onSelected: viewModel.setJurisdiction,
                                  ),
                                  onSuffixTap: () => _showSelectionSheet(
                                    context: context,
                                    title: 'Select jurisdiction',
                                    optionsSelector: (vm) =>
                                        vm.additionalJurisdictions,
                                    selectedValueSelector: (vm) =>
                                        vm.selectedJurisdiction,
                                    onSelected: viewModel.setJurisdiction,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Licence / authorisation number
                                CustomTextField(
                                  label: 'Licence / authorisation number',
                                  hint: 'Enter relevant registration',
                                  controller: viewModel.licenceNumberController,
                                  borderRadius: 14.r,
                                ),
                                SizedBox(height: 16.h),

                                // Supporting authorisation upload card
                                GestureDetector(
                                  onTap: viewModel.pickSupportingDocument,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: isUploaded
                                            ? const Color(0xFF395644)
                                                .withValues(alpha: 0.35)
                                            : const Color(0xFFE5EAE4),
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            if (hasImage)
                                              GestureDetector(
                                                onTap: () => _showImagePreview(
                                                    context, doc!),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.r),
                                                  child: Image.file(
                                                    File(doc!.path!),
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
                                                  color:
                                                      const Color(0xFFEEF3EB),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.r),
                                                ),
                                                child: Icon(
                                                  isUploaded
                                                      ? Icons
                                                          .picture_as_pdf_outlined
                                                      : Icons
                                                          .file_upload_outlined,
                                                  size: 20.sp,
                                                  color:
                                                      const Color(0xFF395644),
                                                ),
                                              ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Supporting authorisation',
                                                    style: TextStyle(
                                                      fontSize: 13.5.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                          0xFF1E2421),
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    doc?.name ??
                                                        'Upload document, if applicable',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      fontWeight: isUploaded
                                                          ? FontWeight.w500
                                                          : FontWeight.w400,
                                                      color: isUploaded
                                                          ? const Color(
                                                              0xFF395644)
                                                          : const Color(
                                                              0xFF7B837E),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (isUploaded)
                                              GestureDetector(
                                                onTap: viewModel
                                                    .removeSupportingDocument,
                                                child: Icon(
                                                  Icons.close_rounded,
                                                  size: 18.sp,
                                                  color:
                                                      const Color(0xFF7B837E),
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
                                            onTap: () => _showImagePreview(
                                                context, doc!),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                              child: Image.file(
                                                File(doc!.path!),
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
                                ),
                                SizedBox(height: 16.h),

                                // Warm amber guidelines info card
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8EAD3),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(top: 2.h),
                                        child: Icon(
                                          Icons.language_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF8C561B),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'International consultation guidelines',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF7A4A16),
                                              ),
                                            ),
                                            SizedBox(height: 5.h),
                                            Text(
                                              'Ensure you hold the necessary authorisation to practise in your selected jurisdictions. Consultation and prescribing depend on applicable eligibility requirements.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFF8A5A23),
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
