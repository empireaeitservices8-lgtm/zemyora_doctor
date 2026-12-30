import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/plans/view_model/wellness_plan_view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class WellnessEditPlanScreen extends StatefulWidget {
  static const routeName = '/WellnessEditPlanScreen';

  final WellnessPlanParams params;

  const WellnessEditPlanScreen({
    super.key,
    this.params = const WellnessPlanParams(),
  });

  @override
  State<WellnessEditPlanScreen> createState() => _WellnessEditPlanScreenState();
}

class _WellnessEditPlanScreenState extends State<WellnessEditPlanScreen> {
  late final WellnessPlanViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessPlanViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _viewModel.reminderTime,
    );
    if (picked != null) {
      _viewModel.setReminderTime(picked);
    }
  }

  void _showDurationSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDE3DC),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  'Select duration',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
                SizedBox(height: 10.h),
                ...WellnessPlanViewModel.durationOptions.map((days) {
                  final selected = _viewModel.durationDays == days;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '$days days',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    trailing: selected
                        ? Icon(
                            Icons.check_rounded,
                            color: const Color(0xFF395644),
                            size: 20.sp,
                          )
                        : null,
                    onTap: () {
                      _viewModel.setDurationDays(days);
                      Navigator.pop(sheetCtx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showHabitEditorSheet({WellnessHabitItem? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String selectedFreq =
        existing?.frequency ?? WellnessPlanViewModel.frequencyOptions.first;
    String selectedTime =
        existing?.timeOfDay ?? WellnessPlanViewModel.timeOfDayOptions.first;
    WellnessHabitIconType selectedIcon =
        existing?.iconType ?? WellnessHabitIconType.leaf;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                14.h,
                20.w,
                MediaQuery.of(ctx).viewInsets.bottom + 20.h,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDE3DC),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          existing == null ? 'Add daily habit' : 'Edit habit',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                        if (existing != null && _viewModel.habits.length > 1)
                          TextButton(
                            onPressed: () {
                              _viewModel.removeHabit(existing.id);
                              Navigator.pop(sheetCtx);
                            },
                            child: Text(
                              'Remove',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFA93B3B),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    CustomTextField(
                      padding: EdgeInsets.zero,
                      label: 'Habit title',
                      hint: 'e.g. Morning routine',
                      controller: titleCtrl,
                      borderRadius: 14.r,
                    ),
                    SizedBox(height: 10.h),
                    CustomTextField(
                      padding: EdgeInsets.zero,
                      label: 'Short guidance (optional)',
                      hint: 'e.g. A consistent morning check-in',
                      controller: descCtrl,
                      borderRadius: 14.r,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Frequency',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: WellnessPlanViewModel.frequencyOptions.map((f) {
                        final isSel = selectedFreq == f;
                        return ChoiceChip(
                          label: Text(f),
                          selected: isSel,
                          selectedColor: const Color(0xFF395644),
                          backgroundColor: const Color(0xFFEEF3EB),
                          labelStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: isSel
                                ? Colors.white
                                : const Color(0xFF284233),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18.r),
                            side: BorderSide.none,
                          ),
                          onSelected: (_) =>
                              setSheetState(() => selectedFreq = f),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Time of day',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: WellnessPlanViewModel.timeOfDayOptions.map((t) {
                        final isSel = selectedTime == t;
                        return ChoiceChip(
                          label: Text(t),
                          selected: isSel,
                          selectedColor: const Color(0xFF395644),
                          backgroundColor: const Color(0xFFEEF3EB),
                          labelStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: isSel
                                ? Colors.white
                                : const Color(0xFF284233),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18.r),
                            side: BorderSide.none,
                          ),
                          onSelected: (_) =>
                              setSheetState(() => selectedTime = t),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraPrimaryButton(
                      text: existing == null ? 'Add habit' : 'Save habit',
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) {
                          showToast('Please enter a habit title.');
                          return;
                        }
                        if (existing == null) {
                          _viewModel.addHabit(
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            frequency: selectedFreq,
                            timeOfDay: selectedTime,
                            iconType: selectedIcon,
                          );
                        } else {
                          _viewModel.updateHabit(
                            existing.id,
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            frequency: selectedFreq,
                            timeOfDay: selectedTime,
                            iconType: selectedIcon,
                          );
                        }
                        Navigator.pop(sheetCtx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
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
                child: Consumer<WellnessPlanViewModel>(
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
                                            viewModel.params.isCreate
                                                ? 'Create wellness plan'
                                                : 'Edit wellness plan',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            viewModel.params.isCreate
                                                ? "Set up ${viewModel.params.clientName}'s personalised programme"
                                                : "Manage ${viewModel.params.clientName}'s active programme",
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
                                SizedBox(height: 16.h),

                                // Client row
                                Row(
                                  children: [
                                    Container(
                                      width: 44.w,
                                      height: 44.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDFEBD7),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        size: 24.sp,
                                        color: const Color(0xFF395644),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            viewModel.params.clientName,
                                            style: TextStyle(
                                              fontSize: 15.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            viewModel.params.clientStatus,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE4EFE1),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Text(
                                        viewModel.params.isCreate
                                            ? 'New plan'
                                            : viewModel.params.planStatusLabel,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF284233),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),

                                // Programme name
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Programme name',
                                  hint: 'e.g. 7-day daily habits journey',
                                  controller: viewModel.programmeNameController,
                                  borderRadius: 14.r,
                                ),
                                SizedBox(height: 12.h),

                                // Wellness goal
                                CustomTextField(
                                  padding: EdgeInsets.zero,
                                  label: 'Wellness goal',
                                  hint: 'e.g. Build a consistent everyday routine',
                                  controller: viewModel.wellnessGoalController,
                                  borderRadius: 14.r,
                                ),
                                SizedBox(height: 12.h),

                                // Start date & Duration row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wp_start_${viewModel.formattedStartDate}'),
                                        padding: EdgeInsets.zero,
                                        label: 'Start date',
                                        initialValue:
                                            viewModel.formattedStartDate,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _pickDate(
                                          initialDate: viewModel.startDate,
                                          onPicked: viewModel.setStartDate,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.calendar_today_outlined,
                                          size: 17.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wp_dur_${viewModel.durationLabel}'),
                                        padding: EdgeInsets.zero,
                                        label: 'Duration',
                                        initialValue: viewModel.durationLabel,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: _showDurationSheet,
                                        suffixWidget: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),

                                // Daily habits header + Add habit pill
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Daily habits (${viewModel.habits.length})',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _showHabitEditorSheet(),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14.w,
                                          vertical: 8.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE4EFE1),
                                          borderRadius:
                                              BorderRadius.circular(18.r),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.add_rounded,
                                              size: 16.sp,
                                              color: const Color(0xFF284233),
                                            ),
                                            SizedBox(width: 4.w),
                                            Text(
                                              'Add habit',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF284233),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),

                                // Habit cards
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: viewModel.habits.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 10.h),
                                  itemBuilder: (_, index) {
                                    final habit = viewModel.habits[index];
                                    return GestureDetector(
                                      onTap: () => _showHabitEditorSheet(
                                        existing: habit,
                                      ),
                                      child: Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.all(14.w),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(16.r),
                                          border: Border.all(
                                            color: const Color(0xFFE5EAE4),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40.w,
                                              height: 40.w,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEEF3EB),
                                                borderRadius:
                                                    BorderRadius.circular(10.r),
                                              ),
                                              child: Icon(
                                                habit.iconData,
                                                size: 19.sp,
                                                color: const Color(0xFF395644),
                                              ),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    habit.title,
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
                                                    habit.scheduleLabel,
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      color: const Color(
                                                          0xFF7B837E),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Icon(
                                              Icons.edit_outlined,
                                              size: 18.sp,
                                              color: const Color(0xFF5D6660),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 14.h),

                                // Daily reminder & Next check-in row
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wp_rem_${viewModel.formattedReminder}'),
                                        padding: EdgeInsets.zero,
                                        label: 'Daily reminder',
                                        initialValue:
                                            viewModel.formattedReminder,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: _pickReminderTime,
                                        suffixWidget: Icon(
                                          Icons.access_time_rounded,
                                          size: 17.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomTextField(
                                        key: ValueKey(
                                            'wp_next_${viewModel.formattedNextCheckIn}'),
                                        padding: EdgeInsets.zero,
                                        label: 'Next check-in',
                                        initialValue:
                                            viewModel.formattedNextCheckIn,
                                        readOnly: true,
                                        borderRadius: 14.r,
                                        onClick: () => _pickDate(
                                          initialDate:
                                              viewModel.nextCheckInDate,
                                          onPicked:
                                              viewModel.setNextCheckInDate,
                                        ),
                                        suffixWidget: Icon(
                                          Icons.calendar_today_outlined,
                                          size: 17.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Save wellness plan button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save wellness plan',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.savePlan(context),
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
