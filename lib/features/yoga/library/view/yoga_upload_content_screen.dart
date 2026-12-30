import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart';
import 'package:zemyora_doctor/features/yoga/library/view_model/yoga_upload_content_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaUploadContentParams {
  final bool isEdit;
  final String initialTitle;
  final YogaLibraryItemModel? existingItem;

  const YogaUploadContentParams({
    this.isEdit = false,
    this.initialTitle = '',
    this.existingItem,
  });
}

class YogaUploadContentScreen extends StatefulWidget {
  static const routeName = '/YogaUploadContentScreen';

  final YogaUploadContentParams params;

  const YogaUploadContentScreen({
    super.key,
    this.params = const YogaUploadContentParams(),
  });

  @override
  State<YogaUploadContentScreen> createState() =>
      _YogaUploadContentScreenState();
}

class _YogaUploadContentScreenState extends State<YogaUploadContentScreen> {
  late final YogaUploadContentViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaUploadContentViewModel(
      isEdit: widget.params.isEdit,
      initialTitle: widget.params.initialTitle,
      existingItem: widget.params.existingItem,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showOptionSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) {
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
                  final isSelected = item == selectedValue;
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
                child: Consumer<YogaUploadContentViewModel>(
                  builder: (context, viewModel, _) {
                    final hasFile = viewModel.mediaFileName != null;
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
                                            viewModel.isEdit
                                                ? 'Edit content'
                                                : 'Upload content',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Add a recording or guided practice',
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

                                // Video / audio file picker card
                                GestureDetector(
                                  onTap: viewModel.pickMediaFile,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 20.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18.r),
                                      border: Border.all(
                                        color: hasFile
                                            ? const Color(0xFF395644)
                                            : const Color(0xFFE5EAE4),
                                        width: hasFile ? 1.2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          hasFile
                                              ? Icons.check_circle_outline_rounded
                                              : Icons.upload_rounded,
                                          size: 24.sp,
                                          color: const Color(0xFF395644),
                                        ),
                                        SizedBox(width: 14.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                hasFile
                                                    ? viewModel.mediaFileName!
                                                    : 'Select a video or audio file',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 3.h),
                                              Text(
                                                'MP4, MOV or supported audio',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color:
                                                      const Color(0xFF707873),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (hasFile)
                                          GestureDetector(
                                            onTap: viewModel.clearMediaFile,
                                            child: Icon(
                                              Icons.close_rounded,
                                              size: 18.sp,
                                              color: const Color(0xFF7B837E),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Title
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Title',
                                  hint: 'Gentle Morning Yoga',
                                  controller: viewModel.titleController,
                                  borderRadius: 14.r,
                                ),

                                // Category & Level row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'uc_cat_${viewModel.selectedCategory}'),
                                        label: 'Category',
                                        initialValue:
                                            viewModel.selectedCategory,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select category',
                                          options: YogaUploadContentViewModel
                                              .categoryOptions,
                                          selectedValue:
                                              viewModel.selectedCategory,
                                          onSelected: viewModel.setCategory,
                                        ),
                                        onSuffixTap: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select category',
                                          options: YogaUploadContentViewModel
                                              .categoryOptions,
                                          selectedValue:
                                              viewModel.selectedCategory,
                                          onSelected: viewModel.setCategory,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.arrow_drop_down_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'uc_lvl_${viewModel.selectedLevel}'),
                                        label: 'Level',
                                        initialValue: viewModel.selectedLevel,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select level',
                                          options: YogaUploadContentViewModel
                                              .levelOptions,
                                          selectedValue:
                                              viewModel.selectedLevel,
                                          onSelected: viewModel.setLevel,
                                        ),
                                        onSuffixTap: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select level',
                                          options: YogaUploadContentViewModel
                                              .levelOptions,
                                          selectedValue:
                                              viewModel.selectedLevel,
                                          onSelected: viewModel.setLevel,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.arrow_drop_down_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // Course / programme
                                CustomTextField(
                                  key: ValueKey(
                                      'uc_course_${viewModel.selectedCourse}'),
                                  label: 'Course / programme',
                                  initialValue: viewModel.selectedCourse,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select course / programme',
                                    options: YogaUploadContentViewModel
                                        .courseOptions,
                                    selectedValue: viewModel.selectedCourse,
                                    onSelected: viewModel.setCourse,
                                  ),
                                  onSuffixTap: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select course / programme',
                                    options: YogaUploadContentViewModel
                                        .courseOptions,
                                    selectedValue: viewModel.selectedCourse,
                                    onSelected: viewModel.setCourse,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Access
                                CustomTextField(
                                  key: ValueKey(
                                      'uc_access_${viewModel.selectedAccess}'),
                                  label: 'Access',
                                  initialValue: viewModel.selectedAccess,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select access',
                                    options: YogaUploadContentViewModel
                                        .accessOptions,
                                    selectedValue: viewModel.selectedAccess,
                                    onSelected: viewModel.setAccess,
                                  ),
                                  onSuffixTap: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select access',
                                    options: YogaUploadContentViewModel
                                        .accessOptions,
                                    selectedValue: viewModel.selectedAccess,
                                    onSelected: viewModel.setAccess,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),

                                // Description
                                CustomTextField(
                                  label: 'Description',
                                  hint: 'A guided Hatha yoga practice.',
                                  controller: viewModel.descriptionController,
                                  minLines: 3,
                                  numberOfLines: 4,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                                SizedBox(height: 14.h),

                                // Publication info banner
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
                                          Icons.lock_outline_rounded,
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
                                              'Publication',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              'Only upload content you have permission to share. Admin approval is required.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF5C6B61),
                                                height: 1.4,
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

                        // Sticky bottom CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: viewModel.isEdit
                                ? 'Save changes'
                                : 'Review content',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.reviewContent(context),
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
