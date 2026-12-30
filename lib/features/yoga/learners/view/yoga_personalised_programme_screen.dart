import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_personalised_programme_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaPersonalisedProgrammeScreen extends StatefulWidget {
  static const routeName = '/YogaPersonalisedProgrammeScreen';

  final YogaPersonalisedProgrammeParams params;

  const YogaPersonalisedProgrammeScreen({
    super.key,
    this.params = const YogaPersonalisedProgrammeParams(),
  });

  @override
  State<YogaPersonalisedProgrammeScreen> createState() =>
      _YogaPersonalisedProgrammeScreenState();
}

class _YogaPersonalisedProgrammeScreenState
    extends State<YogaPersonalisedProgrammeScreen> {
  late final YogaPersonalisedProgrammeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaPersonalisedProgrammeViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchProgramme();
    });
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

  void _showChoosePracticeSheet({
    required BuildContext context,
    required String title,
    required String searchHint,
    required String category,
    required YogaPracticeOption? initialSelection,
    required ValueChanged<YogaPracticeOption> onConfirmed,
  }) {
    YogaPracticeOption? tempSelected = initialSelection;
    List<YogaPracticeOption> options = const [];
    bool loading = true;
    bool initialized = false;
    Timer? debounce;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> loadPractices(String q) async {
              setSheetState(() => loading = true);
              final fetched = await _viewModel.fetchPractices(
                category: category,
                query: q,
              );
              if (!ctx.mounted) return;
              setSheetState(() {
                options = fetched;
                loading = false;
              });
            }

            if (!initialized) {
              initialized = true;
              Future.microtask(() => loadPractices(''));
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                10.h,
                20.w,
                MediaQuery.of(ctx).viewInsets.bottom + 24.h,
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6DCD3),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "Select a practice for ${_viewModel.learnerFirstName}'s daily plan.",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            width: 38.w,
                            height: 38.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFE5EAE4),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 19.sp,
                              color: const Color(0xFF283C30),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // Search box
                    Container(
                      height: 46.h,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: const Color(0xFFE5EAE4),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 19.sp,
                            color: const Color(0xFF5D6660),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: TextField(
                              onChanged: (val) {
                                debounce?.cancel();
                                debounce = Timer(
                                  const Duration(milliseconds: 300),
                                  () => loadPractices(val),
                                );
                              },
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                color: const Color(0xFF1E2421),
                              ),
                              decoration: InputDecoration(
                                hintText: searchHint,
                                hintStyle: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF8C948F),
                                ),
                                filled: false,
                                fillColor: Colors.transparent,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // Practice radio options
                    if (loading)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 36.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF395644),
                            strokeWidth: 2.5,
                          ),
                        ),
                      )
                    else if (options.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 32.h),
                        child: Center(
                          child: Text(
                            'No practices found.',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: options.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (_, index) {
                            final opt = options[index];
                            final isSelected = tempSelected != null &&
                                ((opt.id != null &&
                                        tempSelected!.id != null &&
                                        opt.id == tempSelected!.id) ||
                                    opt.title == tempSelected!.title);
                            return GestureDetector(
                              onTap: () =>
                                  setSheetState(() => tempSelected = opt),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFECF2E7)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF395644)
                                        : const Color(0xFFE5EAE4),
                                    width: isSelected ? 1.3 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            opt.title,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          if (opt.metaSubtitle.isNotEmpty) ...[
                                            SizedBox(height: 3.h),
                                            Text(
                                              opt.metaSubtitle,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF6B736E),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 24.w,
                                      height: 24.w,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF395644)
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF395644)
                                              : const Color(0xFFC5CEC2),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Icon(
                                              Icons.check_rounded,
                                              size: 15.sp,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    SizedBox(height: 12.h),
                    Text(
                      'One practice per category',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: const Color(0xFF7B837E),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraPrimaryButton(
                      text: 'Add to programme',
                      onPressed: tempSelected == null
                          ? null
                          : () {
                              onConfirmed(tempSelected!);
                              Navigator.pop(ctx);
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() => debounce?.cancel());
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
                child: Consumer<YogaPersonalisedProgrammeViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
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
                                            'Personalised programme',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            viewModel.subtitle,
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

                                // Programme name
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Programme',
                                  hint: '7-Day Gentle Wellness Journey',
                                  controller: viewModel.programmeController,
                                  borderRadius: 14.r,
                                ),

                                // Level & Start date row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'pp_lvl_${viewModel.selectedLevel}'),
                                        label: 'Level',
                                        initialValue: viewModel.selectedLevel,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select level',
                                          options:
                                              YogaPersonalisedProgrammeViewModel
                                                  .levelOptions,
                                          selectedValue:
                                              viewModel.selectedLevel,
                                          onSelected: viewModel.setLevel,
                                        ),
                                        onSuffixTap: () => _showOptionSheet(
                                          context: context,
                                          title: 'Select level',
                                          options:
                                              YogaPersonalisedProgrammeViewModel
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
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'pp_date_${viewModel.formattedStartDate}'),
                                        label: 'Start date',
                                        initialValue:
                                            viewModel.formattedStartDate,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () async {
                                          final today = DateTime.now();
                                          final first = viewModel.startDate
                                                  .isBefore(today)
                                              ? viewModel.startDate
                                              : today;
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: viewModel.startDate,
                                            firstDate: first,
                                            lastDate: today.add(
                                              const Duration(days: 730),
                                            ),
                                          );
                                          if (picked != null) {
                                            viewModel.setStartDate(picked);
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 18.h),

                                // Daily practices section
                                Text(
                                  'Daily practices',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 10.h),

                                _PracticeItemCard(
                                  icon: Icons.videocam_outlined,
                                  title: 'Yoga',
                                  subtitle: viewModel.yogaSubtitle,
                                  onTap: () => _showChoosePracticeSheet(
                                    context: context,
                                    title: 'Choose yoga',
                                    searchHint: 'Search yoga practices',
                                    category: 'YOGA',
                                    initialSelection: viewModel.selectedYoga,
                                    onConfirmed: viewModel.setYogaPractice,
                                  ),
                                ),
                                SizedBox(height: 10.h),

                                _PracticeItemCard(
                                  icon: Icons.access_time_rounded,
                                  title: 'Meditation',
                                  subtitle: viewModel.meditationSubtitle,
                                  onTap: () => _showChoosePracticeSheet(
                                    context: context,
                                    title: 'Choose meditation',
                                    searchHint: 'Search meditation practices',
                                    category: 'MEDITATION',
                                    initialSelection:
                                        viewModel.selectedMeditation,
                                    onConfirmed:
                                        viewModel.setMeditationPractice,
                                  ),
                                ),
                                SizedBox(height: 10.h),

                                _PracticeItemCard(
                                  icon: Icons.eco_outlined,
                                  title: 'Breathing',
                                  subtitle: viewModel.breathingSubtitle,
                                  onTap: () => _showChoosePracticeSheet(
                                    context: context,
                                    title: 'Choose breathing',
                                    searchHint: 'Search breathing practices',
                                    category: 'BREATHING',
                                    initialSelection:
                                        viewModel.selectedBreathing,
                                    onConfirmed:
                                        viewModel.setBreathingPractice,
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Practice reminder
                                CustomTextField(
                                  key: ValueKey(
                                      'pp_rem_${viewModel.selectedReminder}'),
                                  padding: EdgeInsets.zero,
                                  label: 'Practice reminder',
                                  initialValue: viewModel.selectedReminder,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select practice reminder',
                                    options: YogaPersonalisedProgrammeViewModel
                                        .reminderOptions,
                                    selectedValue: viewModel.selectedReminder,
                                    onSelected: viewModel.setReminder,
                                  ),
                                  onSuffixTap: () => _showOptionSheet(
                                    context: context,
                                    title: 'Select practice reminder',
                                    options: YogaPersonalisedProgrammeViewModel
                                        .reminderOptions,
                                    selectedValue: viewModel.selectedReminder,
                                    onSelected: viewModel.setReminder,
                                  ),
                                  suffixWidget: Icon(
                                    Icons.notifications_none_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Save & assign programme CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save & assign programme',
                            isLoading: viewModel.isSaving,
                            onPressed: () => viewModel.saveAndAssign(context),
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

class _PracticeItemCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PracticeItemCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 20.sp, color: const Color(0xFF395644)),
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
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}
