import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/home/view/yoga_home_screen.dart';
import 'package:zemyora_doctor/features/yoga/learners/view/yoga_learners_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_library_screen.dart';
import 'package:zemyora_doctor/features/yoga/main_page/view_model/yoga_main_page_view_model.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_profile_screen.dart';
import 'package:zemyora_doctor/features/yoga/sessions/view/yoga_sessions_screen.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

class YogaMainPageScreen extends StatefulWidget {
  static const routeName = '/YogaMainPageScreen';

  const YogaMainPageScreen({super.key});

  @override
  State<YogaMainPageScreen> createState() => _YogaMainPageScreenState();
}

class _YogaMainPageScreenState extends State<YogaMainPageScreen> {
  late final YogaMainPageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaMainPageViewModel();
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
      child: Scaffold(
        extendBody: true,
        body: ZemyoraBackgroundWidget(
          child: Consumer<YogaMainPageViewModel>(
            builder: (context, viewModel, _) {
              final pages = [
                YogaHomeScreen(onSwitchTab: viewModel.setTab),
                YogaSessionsScreen(isActive: viewModel.currentIndex == 1),
                YogaLibraryScreen(isActive: viewModel.currentIndex == 2),
                YogaLearnersScreen(isActive: viewModel.currentIndex == 3),
                YogaProfileScreen(isActive: viewModel.currentIndex == 4),
              ];

              return Stack(
                children: [
                  IndexedStack(
                    index: viewModel.currentIndex,
                    children: pages,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: _YogaFloatingBottomNavBar(
                      currentIndex: viewModel.currentIndex,
                      onTap: viewModel.setTab,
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

class _YogaFloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _YogaFloatingBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _YogaNavItemData(label: 'Home', icon: Icons.home_outlined),
    _YogaNavItemData(label: 'Sessions', icon: Icons.calendar_today_outlined),
    _YogaNavItemData(label: 'Library', icon: Icons.menu_book_outlined),
    _YogaNavItemData(label: 'Learners', icon: Icons.people_outline_rounded),
    _YogaNavItemData(label: 'Profile', icon: Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final isSelected = index == currentIndex;

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      padding: EdgeInsets.symmetric(
                        horizontal: isSelected ? 14.w : 8.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF395644)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Icon(
                        item.icon,
                        size: 20.sp,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF5A655E),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF284233)
                            : const Color(0xFF7B837E),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _YogaNavItemData {
  final String label;
  final IconData icon;

  const _YogaNavItemData({
    required this.label,
    required this.icon,
  });
}
