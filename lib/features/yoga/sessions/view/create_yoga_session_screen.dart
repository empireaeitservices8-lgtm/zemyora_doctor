import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view_model/create_yoga_session_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class CreateYogaSessionParams {
  final bool isEdit;
  final YogaSessionModel? existingSession;

  const CreateYogaSessionParams({
    this.isEdit = false,
    this.existingSession,
  });
}

class CreateYogaSessionScreen extends StatefulWidget {
  static const routeName = '/CreateYogaSessionScreen';

  final CreateYogaSessionParams params;

  const CreateYogaSessionScreen({
    super.key,
    this.params = const CreateYogaSessionParams(),
  });

  @override
  State<CreateYogaSessionScreen> createState() =>
      _CreateYogaSessionScreenState();
}

class _CreateYogaSessionScreenState extends State<CreateYogaSessionScreen> {
  late final CreateYogaSessionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CreateYogaSessionViewModel(
      isEdit: widget.params.isEdit,
      existingSession: widget.params.existingSession,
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
                child: Consumer<CreateYogaSessionViewModel>(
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
                                            viewModel.isEdit
                                                ? 'Edit session'
                                                : 'Create session',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Yoga, meditation or breathing',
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

                                // Session cover card
                                GestureDetector(
                                  onTap: viewModel.pickCoverImage,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18.r),
                                      border: Border.all(
                                        color: const Color(0xFFE5EAE4),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                          child: Container(
                                            width: 96.w,
                                            height: 66.h,
                                            color: const Color(0xFFEEF3EB),
                                            child: viewModel.coverImage != null
                                                ? Image.file(
                                                    viewModel.coverImage!,
                                                    fit: BoxFit.cover,
                                                  )
                                                : (viewModel.existingThumbnailUrl !=
                                                            null &&
                                                        viewModel
                                                            .existingThumbnailUrl!
                                                            .isNotEmpty)
                                                    ? CachedNetworkImage(
                                                        imageUrl: viewModel
                                                            .existingThumbnailUrl!,
                                                        fit: BoxFit.cover,
                                                        errorWidget:
                                                            (_, __, ___) =>
                                                                Icon(
                                                          Icons
                                                              .self_improvement_rounded,
                                                          size: 32.sp,
                                                          color: const Color(
                                                              0xFF395644),
                                                        ),
                                                      )
                                                    : Icon(
                                                        Icons
                                                            .self_improvement_rounded,
                                                        size: 32.sp,
                                                        color: const Color(
                                                            0xFF395644),
                                                      ),
                                          ),
                                        ),
                                        SizedBox(width: 14.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Session cover',
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              SizedBox(height: 3.h),
                                              Text(
                                                'Upload / change image',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color:
                                                      const Color(0xFF707873),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Session title
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Session title',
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
                                            'cs_cat_${viewModel.selectedCategory}'),
                                        label: 'Category',
                                        initialValue:
                                            viewModel.selectedCategory,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select category',
                                          options: CreateYogaSessionViewModel
                                              .categoryOptions,
                                          selectedValue:
                                              viewModel.selectedCategory,
                                          onSelected: viewModel.setCategory,
                                        ),
                                        onSuffixTap: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select category',
                                          options: CreateYogaSessionViewModel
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
                                            'cs_lvl_${viewModel.selectedLevel}'),
                                        label: 'Level',
                                        initialValue: viewModel.selectedLevel,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select level',
                                          options: CreateYogaSessionViewModel
                                              .levelOptions,
                                          selectedValue:
                                              viewModel.selectedLevel,
                                          onSelected: viewModel.setLevel,
                                        ),
                                        onSuffixTap: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select level',
                                          options: CreateYogaSessionViewModel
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

                                // Class format & Capacity row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'cs_fmt_${viewModel.selectedFormat}'),
                                        label: 'Class format',
                                        initialValue: viewModel.selectedFormat,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select class format',
                                          options: CreateYogaSessionViewModel
                                              .classFormatOptions,
                                          selectedValue:
                                              viewModel.selectedFormat,
                                          onSelected: viewModel.setFormat,
                                        ),
                                        onSuffixTap: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select class format',
                                          options: CreateYogaSessionViewModel
                                              .classFormatOptions,
                                          selectedValue:
                                              viewModel.selectedFormat,
                                          onSelected: viewModel.setFormat,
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
                                        label: 'Capacity',
                                        hint: '12 learners',
                                        controller:
                                            viewModel.capacityController,
                                        kbType: TextInputType.number,
                                        readOnly:
                                            viewModel.selectedFormat ==
                                                'Individual',
                                        borderRadius: 14.r,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(3),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                // Date & Start time (IST) row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'cs_date_${viewModel.formattedDate}'),
                                        label: 'Date',
                                        initialValue: viewModel.formattedDate,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () async {
                                          final now = DateTime.now();
                                          final today = DateTime(
                                            now.year,
                                            now.month,
                                            now.day,
                                          );
                                          final initial = viewModel.selectedDate
                                                  .isBefore(today)
                                              ? today
                                              : viewModel.selectedDate;
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: initial,
                                            firstDate: today,
                                            lastDate: today.add(
                                              const Duration(days: 365),
                                            ),
                                          );
                                          if (picked != null) {
                                            viewModel.setDate(picked);
                                          }
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'cs_time_${viewModel.formattedStartTime}'),
                                        label: 'Start time (IST)',
                                        initialValue:
                                            viewModel.formattedStartTime,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () async {
                                          final picked = await showTimePicker(
                                            context: context,
                                            initialTime: viewModel.startTime,
                                          );
                                          if (picked != null) {
                                            viewModel.setStartTime(picked);
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                // Duration & Fee per session row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'cs_dur_${viewModel.selectedDuration}'),
                                        label: 'Duration',
                                        initialValue:
                                            viewModel.selectedDuration,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select duration',
                                          options: CreateYogaSessionViewModel
                                              .durationOptions,
                                          selectedValue:
                                              viewModel.selectedDuration,
                                          onSelected: viewModel.setDuration,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Fee per session',
                                        hint: '350',
                                        controller: viewModel.feeController,
                                        kbType: TextInputType.number,
                                        borderRadius: 14.r,
                                        prefixWidget: Padding(
                                          padding: EdgeInsets.only(
                                            left: 12.w,
                                            right: 4.w,
                                          ),
                                          child: Text(
                                            '₹',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF283C30),
                                            ),
                                          ),
                                        ),
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(5),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                // Description
                                CustomTextField(
                                  label: 'Description',
                                  hint: 'A gentle guided Hatha practice.',
                                  controller: viewModel.descriptionController,
                                  minLines: 3,
                                  numberOfLines: 4,
                                  borderRadius: 14.r,
                                  contentPadding: EdgeInsets.all(14.w),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Publish session CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: viewModel.isEdit
                                ? 'Save changes'
                                : 'Publish session',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.publishSession(context),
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
