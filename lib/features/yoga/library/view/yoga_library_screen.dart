import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_content_review_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_upload_content_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view_model/yoga_content_review_view_model.dart';
import 'package:zemyora_doctor/features/yoga/library/view_model/yoga_library_view_model.dart';

class YogaLibraryScreen extends StatefulWidget {
  final bool isActive;

  const YogaLibraryScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<YogaLibraryScreen> createState() => _YogaLibraryScreenState();
}

class _YogaLibraryScreenState extends State<YogaLibraryScreen> {
  late final YogaLibraryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaLibraryViewModel();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _viewModel.fetchLibrary();
      });
    }
  }

  @override
  void didUpdateWidget(covariant YogaLibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchLibrary(showLoader: !_viewModel.hasLoadedOnce);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openUploadContent() async {
    final result = await Navigator.pushNamed(
      context,
      YogaUploadContentScreen.routeName,
    );
    if (!mounted) return;
    if (result == true) {
      _viewModel.markContentSubmitted();
    } else if (result == 'draft_saved') {
      _viewModel.fetchLibrary(showLoader: false);
    }
  }

  Future<void> _openContentItem(YogaLibraryItemModel item) async {
    final result = await Navigator.pushNamed(
      context,
      YogaContentReviewScreen.routeName,
      arguments: YogaContentReviewParams(
        contentId: item.id,
        item: item,
        title: item.title,
        category: item.categoryLabel,
        level: item.levelLabel,
        durationLabel:
            item.durationMinutes > 0 ? '${item.durationMinutes} min' : '',
        sourceLabel: item.displayStatusLabel,
        course: item.courseName,
        access: item.accessLabel,
      ),
    );
    if (!mounted) return;
    if (result == true) {
      _viewModel.markContentSubmitted();
    } else {
      _viewModel.fetchLibrary(showLoader: false);
    }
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
          child: Consumer<YogaLibraryViewModel>(
            builder: (context, viewModel, _) {
              final items = viewModel.items;
              return Stack(
                children: [
                  RefreshIndicator(
                    color: const Color(0xFF395644),
                    onRefresh: () => viewModel.fetchLibrary(showLoader: false),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 170.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Library',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            'Yoga • Meditation • Breathing',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF6B736E),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // 4-tab filter bar
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF2E8),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              children: [
                                _LibraryFilterTab(
                                  label: 'All',
                                  isSelected: viewModel.selectedFilter ==
                                      YogaLibraryFilter.all,
                                  onTap: () => viewModel
                                      .setFilter(YogaLibraryFilter.all),
                                ),
                                _LibraryFilterTab(
                                  label: 'Drafts',
                                  isSelected: viewModel.selectedFilter ==
                                      YogaLibraryFilter.drafts,
                                  onTap: () => viewModel
                                      .setFilter(YogaLibraryFilter.drafts),
                                ),
                                _LibraryFilterTab(
                                  label: 'In review',
                                  isSelected: viewModel.selectedFilter ==
                                      YogaLibraryFilter.inReview,
                                  onTap: () => viewModel
                                      .setFilter(YogaLibraryFilter.inReview),
                                ),
                                _LibraryFilterTab(
                                  label: 'Published',
                                  isSelected: viewModel.selectedFilter ==
                                      YogaLibraryFilter.published,
                                  onTap: () => viewModel
                                      .setFilter(YogaLibraryFilter.published),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 18.h),

                          Text(
                            'Your content',
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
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
                              items.isEmpty)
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
                                    onPressed: () => viewModel.fetchLibrary(),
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
                          else if (items.isEmpty)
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
                                    Icons.video_library_outlined,
                                    size: 28.sp,
                                    color: const Color(0xFF8C9790),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'No content in this tab yet.',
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
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 12.h),
                              itemBuilder: (_, index) {
                                final item = items[index];
                                final (badgeBg, badgeFg) =
                                    switch (item.contentStatus) {
                                  YogaContentStatus.draft => (
                                      const Color(0xFFECEFEA),
                                      const Color(0xFF4F5D54),
                                    ),
                                  YogaContentStatus.inReview => (
                                      const Color(0xFFF8EAD3),
                                      const Color(0xFF8C561B),
                                    ),
                                  YogaContentStatus.published => (
                                      const Color(0xFFDFECDB),
                                      const Color(0xFF284233),
                                    ),
                                };

                                return GestureDetector(
                                  onTap: () => _openContentItem(item),
                                  child: Container(
                                    padding: EdgeInsets.all(12.w),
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
                                          width: 82.w,
                                          height: 62.h,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDFEBD7),
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                          ),
                                          child: Center(
                                            child: Container(
                                              width: 30.w,
                                              height: 30.w,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFF284636),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.play_arrow_rounded,
                                                size: 18.sp,
                                                color: Colors.white,
                                              ),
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
                                                item.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF1E2421),
                                                ),
                                              ),
                                              if (item.metaLine.isNotEmpty) ...[
                                                SizedBox(height: 3.h),
                                                Text(
                                                  item.metaLine,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    color:
                                                        const Color(0xFF7B837E),
                                                  ),
                                                ),
                                              ],
                                              SizedBox(height: 6.h),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 10.w,
                                                  vertical: 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badgeBg,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12.r),
                                                ),
                                                child: Text(
                                                  item.displayStatusLabel,
                                                  style: TextStyle(
                                                    fontSize: 10.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: badgeFg,
                                                  ),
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
                              },
                            ),

                          if (viewModel.showSubmittedBanner) ...[
                            SizedBox(height: 14.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECF2E7),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 24.w,
                                    height: 24.w,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF395644),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 15.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Submitted for approval',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1E2421),
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          'Your recording is now in review.\nIt will be published only after approval.',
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
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Floating Upload content CTA above bottom nav bar
                  Positioned(
                    left: 20.w,
                    right: 20.w,
                    bottom: 92.h,
                    child: SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: _openUploadContent,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF395644),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_rounded, size: 19.sp),
                            SizedBox(width: 8.w),
                            Text(
                              'Upload content',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LibraryFilterTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LibraryFilterTab({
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
              fontSize: 11.5.sp,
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
