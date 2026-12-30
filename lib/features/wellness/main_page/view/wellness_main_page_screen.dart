import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_clients_screen.dart';
import 'package:zemyora_doctor/features/wellness/home/view/wellness_home_screen.dart';
import 'package:zemyora_doctor/features/wellness/main_page/view_model/wellness_main_page_view_model.dart';
import 'package:zemyora_doctor/features/wellness/profile/view/wellness_profile_screen.dart';
import 'package:zemyora_doctor/features/wellness/schedule/view/wellness_schedule_screen.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

class WellnessMainPageScreen extends StatefulWidget {
  static const routeName = '/WellnessMainPageScreen';

  const WellnessMainPageScreen({super.key});

  @override
  State<WellnessMainPageScreen> createState() => _WellnessMainPageScreenState();
}

class _WellnessMainPageScreenState extends State<WellnessMainPageScreen> {
  late final WellnessMainPageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessMainPageViewModel();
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
          child: Consumer<WellnessMainPageViewModel>(
            builder: (context, viewModel, _) {
              final pages = [
                WellnessHomeScreen(onSwitchTab: viewModel.setTab),
                WellnessScheduleScreen(isActive: viewModel.currentIndex == 1),
                WellnessClientsScreen(isActive: viewModel.currentIndex == 2),
                WellnessProfileScreen(isActive: viewModel.currentIndex == 3),
              ];

              return Stack(
                children: [
                  IndexedStack(
                    index: viewModel.currentIndex,
                    children: pages,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: _WellnessFloatingBottomNavBar(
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

class _WellnessFloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _WellnessFloatingBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _WellnessNavItemData(label: 'Home', icon: Icons.home_outlined),
    _WellnessNavItemData(label: 'Schedule', icon: Icons.calendar_today_outlined),
    _WellnessNavItemData(label: 'Clients', icon: Icons.people_outline_rounded),
    _WellnessNavItemData(label: 'Profile', icon: Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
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
                        horizontal: isSelected ? 18.w : 10.w,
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
                        fontSize: 10.5.sp,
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

class _WellnessNavItemData {
  final String label;
  final IconData icon;

  const _WellnessNavItemData({
    required this.label,
    required this.icon,
  });
}
