import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/learners/view/yoga_learner_details_screen.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_learner_details_view_model.dart';
import 'package:zemyora_doctor/features/yoga/learners/view_model/yoga_learners_view_model.dart';

class YogaLearnersScreen extends StatefulWidget {
  final bool isActive;

  const YogaLearnersScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<YogaLearnersScreen> createState() => _YogaLearnersScreenState();
}

class _YogaLearnersScreenState extends State<YogaLearnersScreen> {
  late final YogaLearnersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaLearnersViewModel();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _viewModel.fetchLearners();
      });
    }
  }

  @override
  void didUpdateWidget(covariant YogaLearnersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchLearners(showLoader: !_viewModel.hasLoadedOnce);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
        child: SafeArea(
          bottom: false,
          child: Consumer<YogaLearnersViewModel>(
            builder: (context, viewModel, _) {
              final students = viewModel.filteredStudents;
              return RefreshIndicator(
                color: const Color(0xFF395644),
                onRefresh: () => viewModel.fetchLearners(showLoader: false),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 110.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Students',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Manage your current and previous students',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF6B736E),
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Search students field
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
                              size: 20.sp,
                              color: const Color(0xFF5D6660),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: TextField(
                                controller: viewModel.searchController,
                                onChanged: viewModel.onSearchChanged,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  color: const Color(0xFF1E2421),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search students',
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

                      // All students / Current students tabs
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDF2E8),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            _StudentTabPill(
                              label: 'All students (${viewModel.allCount})',
                              isSelected:
                                  viewModel.selectedTab == YogaStudentsTab.all,
                              onTap: () =>
                                  viewModel.setTab(YogaStudentsTab.all),
                            ),
                            _StudentTabPill(
                              label:
                                  'Current students (${viewModel.currentCount})',
                              isSelected: viewModel.selectedTab ==
                                  YogaStudentsTab.current,
                              onTap: () =>
                                  viewModel.setTab(YogaStudentsTab.current),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),

                      // Section header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            viewModel.sectionTitle,
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          Text(
                            '${students.length} ${students.length == 1 ? 'student' : 'students'}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF7B837E),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),

                      if (viewModel.isLoading)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 48.h),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF395644),
                              strokeWidth: 2.5,
                            ),
                          ),
                        )
                      else if (viewModel.errorMessage != null &&
                          students.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 26.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 28.sp,
                                color: const Color(0xFF8C9790),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                viewModel.errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              TextButton(
                                onPressed: () => viewModel.fetchLearners(),
                                child: Text(
                                  'Retry',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF395644),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (students.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 28.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.people_outline_rounded,
                                size: 28.sp,
                                color: const Color(0xFF8C9790),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'No students found.',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: students.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (_, index) {
                            final student = students[index];
                            return GestureDetector(
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  YogaLearnerDetailsScreen.routeName,
                                  arguments: YogaLearnerDetailsParams(
                                    id: student.id,
                                    name: student.name,
                                    level: student.level,
                                    country: student.country,
                                  ),
                                );
                                if (mounted) {
                                  viewModel.fetchLearners(showLoader: false);
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48.w,
                                      height: 48.w,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F0E4),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Text(
                                        student.initials,
                                        style: TextStyle(
                                          fontSize: 14.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF284233),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            student.name,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          if (student.subtitle.isNotEmpty) ...[
                                            SizedBox(height: 2.h),
                                            Text(
                                              student.subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF7B837E),
                                              ),
                                            ),
                                          ],
                                          SizedBox(height: 6.h),
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 9.w,
                                                  vertical: 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: student.isCurrent
                                                      ? const Color(0xFFDFECDB)
                                                      : const Color(0xFFECEFEA),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12.r),
                                                ),
                                                child: Text(
                                                  student.statusLabel,
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: student.isCurrent
                                                        ? const Color(
                                                            0xFF284233)
                                                        : const Color(
                                                            0xFF5A655E),
                                                  ),
                                                ),
                                              ),
                                              if (student
                                                  .activityText.isNotEmpty) ...[
                                                SizedBox(width: 8.w),
                                                Expanded(
                                                  child: Text(
                                                    student.activityText,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 10.5.sp,
                                                      color: const Color(
                                                          0xFF7B837E),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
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
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StudentTabPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StudentTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 36.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? const Color(0xFF1E2421)
                  : const Color(0xFF6B736E),
            ),
          ),
        ),
      ),
    );
  }
}
