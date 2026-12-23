import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/create_profile_upload_documents/view_model/create_profile_upload_documents_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

class CreateProfileUploadDocumentsScreen extends StatefulWidget {
  static const routeName = '/CreateProfileUploadDocumentsScreen';

  const CreateProfileUploadDocumentsScreen({super.key});

  @override
  State<CreateProfileUploadDocumentsScreen> createState() =>
      _CreateProfileUploadDocumentsScreenState();
}

class _CreateProfileUploadDocumentsScreenState
    extends State<CreateProfileUploadDocumentsScreen> {
  late final CreateProfileUploadDocumentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CreateProfileUploadDocumentsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildDocumentCard({
    required String title,
    required String? uploadedFileName,
    required VoidCallback onUploadTap,
  }) {
    final isUploaded = uploadedFileName != null;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isUploaded
              ? const Color(0xFF395644).withValues(alpha: 0.35)
              : const Color(0xFFE7ECE6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFDFECDB),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  isUploaded
                      ? Icons.check_circle_outline_rounded
                      : Icons.description_outlined,
                  size: 22.sp,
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
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      uploadedFileName ?? 'PDF, JPG or PNG',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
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
            ],
          ),
          SizedBox(height: 6.h),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onUploadTap,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFDFECDB),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.file_upload_outlined,
                      size: 15.sp,
                      color: const Color(0xFF395644),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      isUploaded ? 'Change' : 'Upload',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF283C30),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: ZemyoraBackgroundWidget(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Consumer<CreateProfileUploadDocumentsViewModel>(
                builder: (context, viewModel, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CreateProfileStepHeader(
                        title: 'Upload documents',
                        currentStep: 3,
                        subtitle:
                            'Upload documents to support your professional profile.',
                      ),
                      SizedBox(height: 20.h),
                      _buildDocumentCard(
                        title: 'Registration certificate *',
                        uploadedFileName:
                            viewModel.registrationCertificateName,
                        onUploadTap: () => viewModel.pickDocument(
                          DocumentUploadType.registrationCertificate,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      _buildDocumentCard(
                        title: 'Qualification certificate *',
                        uploadedFileName:
                            viewModel.qualificationCertificateName,
                        onUploadTap: () => viewModel.pickDocument(
                          DocumentUploadType.qualificationCertificate,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      _buildDocumentCard(
                        title: 'Identity document *',
                        uploadedFileName: viewModel.identityDocumentName,
                        onUploadTap: () => viewModel.pickDocument(
                          DocumentUploadType.identityDocument,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      // Privacy banner
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDFECDB).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: Icon(
                                Icons.verified_user_outlined,
                                size: 22.sp,
                                color: const Color(0xFF395644),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your documents are private',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF283C30),
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'They are shared with authorized reviewers for account verification only.',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF53675B),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22.h),
                      // Confirmation checkbox
                      GestureDetector(
                        onTap: viewModel.toggleConfirmation,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 22.w,
                              height: 22.w,
                              decoration: BoxDecoration(
                                color: viewModel.isConfirmed
                                    ? const Color(0xFF395644)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: viewModel.isConfirmed
                                      ? const Color(0xFF395644)
                                      : const Color(0xFF7B837E),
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
                                'I confirm the details provided are accurate.',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF2B352F),
                                ),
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
                      SizedBox(height: 32.h),
                      ZemyoraPrimaryButton(
                        text: 'Submit profile',
                        onPressed: () => viewModel.submitProfile(context),
                      ),
                      SizedBox(height: 16.h),
                      Center(
                        child: Text(
                          'You can review your status after submitting.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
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
