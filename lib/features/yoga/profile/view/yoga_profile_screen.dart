import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_account_settings_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_help_support_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_profile_credentials_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view/yoga_teaching_settings_screen.dart';
import 'package:zemyora_doctor/features/yoga/profile/view_model/yoga_profile_view_model.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_personal_details_screen.dart';

class YogaProfileScreen extends StatefulWidget {
  final bool isActive;

  const YogaProfileScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<YogaProfileScreen> createState() => _YogaProfileScreenState();
}

class _YogaProfileScreenState extends State<YogaProfileScreen> {
  late final YogaProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaProfileViewModel();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _viewModel.fetchProfile();
      });
    }
  }

  @override
  void didUpdateWidget(covariant YogaProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchProfile(showLoader: !_viewModel.hasLoadedOnce);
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
          child: Consumer<YogaProfileViewModel>(
            builder: (context, viewModel, _) {
              return Stack(
                children: [
                  RefreshIndicator(
                    color: const Color(0xFF395644),
                    onRefresh: () => viewModel.fetchProfile(showLoader: false),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 170.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          'Your teaching workspace',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Dark forest instructor card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF284636),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14.r),
                                child: Container(
                                  width: 82.w,
                                  height: 92.h,
                                  color: const Color(0xFF3A5B49),
                                  child: viewModel.profilePhotoUrl != null &&
                                          viewModel.profilePhotoUrl!.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: viewModel.profilePhotoUrl!,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) => Icon(
                                            Icons.self_improvement_rounded,
                                            size: 40.sp,
                                            color: const Color(0xFFDCE7D5),
                                          ),
                                        )
                                      : Icon(
                                          Icons.self_improvement_rounded,
                                          size: 40.sp,
                                          color: const Color(0xFFDCE7D5),
                                        ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      viewModel.instructorName,
                                      style: TextStyle(
                                        fontSize: 17.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      viewModel.subtitleMeta,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: const Color(0xFFC8D7C8),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    SizedBox(
                                      height: 34.h,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          final updated =
                                              await Navigator.pushNamed(
                                            context,
                                            YogaPersonalDetailsScreen.routeName,
                                            arguments:
                                                const YogaPersonalDetailsParams(
                                              isEdit: true,
                                            ),
                                          );
                                          if (updated == true && mounted) {
                                            viewModel.fetchProfile(
                                              showLoader: false,
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFDCE7D5),
                                          foregroundColor:
                                              const Color(0xFF1E3227),
                                          elevation: 0,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 22.w,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18.r),
                                          ),
                                        ),
                                        child: Text(
                                          'Edit profile',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Profile menu tiles
                        _YogaProfileTile(
                          icon: Icons.description_outlined,
                          title: 'Teaching credentials',
                          subtitle: 'Qualifications and specialisations',
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              YogaProfileCredentialsScreen.routeName,
                            );
                          },
                        ),
                        SizedBox(height: 12.h),
                        _YogaProfileTile(
                          icon: Icons.calendar_today_outlined,
                          title: 'Class fees & availability',
                          subtitle: 'Manage sessions and teaching hours',
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              YogaTeachingSettingsScreen.routeName,
                            );
                          },
                        ),
                        SizedBox(height: 12.h),
                        _YogaProfileTile(
                          icon: Icons.notifications_none_rounded,
                          title: 'Notifications & language',
                          subtitle: 'Manage preferences',
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              YogaAccountSettingsScreen.routeName,
                            );
                          },
                        ),
                        SizedBox(height: 12.h),
                        _YogaProfileTile(
                          icon: Icons.people_outline_rounded,
                          title: 'Help & support',
                          subtitle: 'Contact Zemyora',
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              YogaHelpSupportScreen.routeName,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  ),

                  // Sign out button pinned above bottom nav bar
                  Positioned(
                    left: 20.w,
                    right: 20.w,
                    bottom: 92.h,
                    child: GestureDetector(
                      onTap: viewModel.isSigningOut
                          ? null
                          : () => viewModel.signOut(context),
                      child: Container(
                        width: double.infinity,
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25.r),
                          border: Border.all(
                            color: const Color(0xFFE5EAE4),
                            width: 1,
                          ),
                        ),
                        child: viewModel.isSigningOut
                            ? Center(
                                child: SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Color(0xFF395644),
                                  ),
                                ),
                              )
                            : Stack(
                                alignment: Alignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Icon(
                                      Icons.logout_rounded,
                                      size: 19.sp,
                                      color: const Color(0xFF283C30),
                                    ),
                                  ),
                                  Text(
                                    'Sign out',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E2421),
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

class _YogaProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _YogaProfileTile({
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
