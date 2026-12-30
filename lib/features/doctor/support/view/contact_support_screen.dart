import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/support/view_model/contact_support_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class ContactSupportScreen extends StatefulWidget {
  static const routeName = '/ContactSupportScreen';

  const ContactSupportScreen({super.key});

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  late final ContactSupportViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ContactSupportViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showTopicPicker(BuildContext context) {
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
                'Select a topic',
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
                itemCount: ContactSupportViewModel.availableTopics.length,
                itemBuilder: (ctx, index) {
                  final topic = ContactSupportViewModel.availableTopics[index];
                  final isSelected = _viewModel.selectedTopic == topic;
                  return ListTile(
                    title: Text(
                      topic,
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
                      _viewModel.setTopic(topic);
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

  // 74B_Support_Request_Submitted
  void _showRequestSubmittedSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 26.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6DCD3),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 24.h),
              Container(
                width: 72.w,
                height: 72.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFDFEBD7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 34.sp,
                  color: const Color(0xFF284233),
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                'Request submitted!',
                style: TextStyle(
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Your support request has been received.\nOur support team will get back to you.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  color: const Color(0xFF6B736E),
                  height: 1.45,
                ),
              ),
              SizedBox(height: 26.h),
              ZemyoraPrimaryButton(
                text: 'Back to support',
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
              ),
            ],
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
                child: Consumer<ContactSupportViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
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
                                            'Contact support',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Send a message to the support team',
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

                                CustomTextField(
                                  key: ValueKey(
                                      'topic_${viewModel.selectedTopic}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Topic',
                                  hint: 'Select a topic',
                                  initialValue: viewModel.selectedTopic,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showTopicPicker(context),
                                  onSuffixTap: () => _showTopicPicker(context),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                CustomTextField(
                                  label: 'Reference ID (optional)',
                                  hint: 'Booking or consultation ID',
                                  controller: viewModel.referenceIdController,
                                  borderRadius: 14.r,
                                ),

                                CustomTextField(
                                  label: 'Describe the issue',
                                  hint: 'Enter the details of your issue.',
                                  controller: viewModel.issueController,
                                  onChanged: viewModel.onIssueChanged,
                                  minLines: 5,
                                  numberOfLines: 6,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                                SizedBox(height: 16.h),

                                // Warm amber Protect patient privacy banner
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8EAD3),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(top: 1.h),
                                        child: Icon(
                                          Icons.verified_user_outlined,
                                          size: 20.sp,
                                          color: const Color(0xFF8C561B),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Protect patient privacy',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF7A4A16),
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              'Do not include sensitive patient records or clinical documents in this message.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF8A5A23),
                                                height: 1.4,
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
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Send support request button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Send support request',
                            isLoading: viewModel.isLoading,
                            onPressed: () async {
                              FocusScope.of(context).unfocus();
                              final ok =
                                  await viewModel.submitSupportRequest();
                              if (ok && context.mounted) {
                                _showRequestSubmittedSheet(context);
                              }
                            },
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
