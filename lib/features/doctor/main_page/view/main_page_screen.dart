import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view/appointments_screen.dart';
import 'package:zemyora_doctor/features/doctor/home/view/home_screen.dart';
import 'package:zemyora_doctor/features/doctor/main_page/view_model/main_page_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/patients_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/profile_screen.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

class MainPageScreen extends StatefulWidget {
  static const routeName = '/MainPageScreen';

  const MainPageScreen({super.key});

  @override
  State<MainPageScreen> createState() => _MainPageScreenState();
}

class _MainPageScreenState extends State<MainPageScreen> {
  late final MainPageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MainPageViewModel();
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
          child: Consumer<MainPageViewModel>(
            builder: (context, viewModel, _) {
              final pages = [
                HomeScreen(onSwitchTab: viewModel.setTab),
                AppointmentsScreen(isActive: viewModel.currentIndex == 1),
                PatientsScreen(isActive: viewModel.currentIndex == 2),
                ProfileScreen(isActive: viewModel.currentIndex == 3),
              ];

              return Stack(
                children: [
                  IndexedStack(
                    index: viewModel.currentIndex,
                    children: pages,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: _FloatingBottomNavBar(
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

class _FloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItemData(label: 'Home', icon: Icons.home_outlined),
    _NavItemData(label: 'Schedule', icon: Icons.calendar_today_outlined),
    _NavItemData(label: 'Patients', icon: Icons.people_outline_rounded),
    _NavItemData(label: 'Profile', icon: Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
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
    );
  }
}

class _NavItemData {
  final String label;
  final IconData icon;

  const _NavItemData({
    required this.label,
    required this.icon,
  });
}
