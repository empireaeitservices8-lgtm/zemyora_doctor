import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/profile/view/wellness_coaching_setup_screen.dart';
import 'package:zemyora_doctor/features/wellness/profile/view/wellness_help_support_screen.dart';
import 'package:zemyora_doctor/features/wellness/profile/view_model/wellness_profile_view_model.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_coaching_credentials_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_coaching_details_screen.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_personal_details_screen.dart';

class WellnessProfileScreen extends StatefulWidget {
  final bool isActive;

  const WellnessProfileScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<WellnessProfileScreen> createState() => _WellnessProfileScreenState();
}

class _WellnessProfileScreenState extends State<WellnessProfileScreen> {
  late final WellnessProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessProfileViewModel();
    _viewModel.fetchProfile();
  }

  @override
  void didUpdateWidget(covariant WellnessProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchProfile(silent: true);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSignOutSheet(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(22.w, 24.h, 22.w, 22.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54.w,
                  height: 54.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9E6E7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    size: 24.sp,
                    color: const Color(0xFFA73A3F),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Sign out?',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'You can sign back in using your mobile number.\nYour profile and bookings will remain saved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: const Color(0xFF6B736E),
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 22.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogCtx);
                      _viewModel.signOut(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA73A3F),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: Text(
                      'Sign out',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                GestureDetector(
                  onTap: () => Navigator.pop(dialogCtx),
                  child: Container(
                    width: double.infinity,
                    height: 48.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: const Color(0xFFE2E8E0),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Stay signed in',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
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
        child: SafeArea(
          bottom: false,
          child: Consumer<WellnessProfileViewModel>(
            builder: (context, viewModel, _) {
              return Stack(
                children: [
                  RefreshIndicator(
                    color: const Color(0xFF395644),
                    onRefresh: () => viewModel.fetchProfile(silent: true),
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
                          'Your wellness coaching workspace',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF6B736E),
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Dark forest coach card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF284636),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 82.w,
                                height: 92.h,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3A5B49),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: viewModel.profilePhotoUrl != null
                                    ? Image.network(
                                        viewModel.profilePhotoUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.eco_outlined,
                                          size: 38.sp,
                                          color: const Color(0xFFDCE7D5),
                                        ),
                                      )
                                    : Icon(
                                        Icons.eco_outlined,
                                        size: 38.sp,
                                        color: const Color(0xFFDCE7D5),
                                      ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      viewModel.coachName,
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
                                            WellnessPersonalDetailsScreen
                                                .routeName,
                                            arguments:
                                                const WellnessPersonalDetailsParams(
                                              isEdit: true,
                                            ),
                                          );
                                          if (updated == true && mounted) {
                                            viewModel.fetchProfile(
                                                silent: true);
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
                        _WellnessProfileTile(
                          icon: Icons.eco_outlined,
                          title: 'Coaching details',
                          subtitle: 'Focus areas and experience',
                          onTap: () => Navigator.pushNamed(
                            context,
                            WellnessCoachingDetailsScreen.routeName,
                            arguments:
                                const WellnessCoachingDetailsParams(isEdit: true),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _WellnessProfileTile(
                          icon: Icons.description_outlined,
                          title: 'Coaching credentials',
                          subtitle: 'Training and qualifications',
                          onTap: () => Navigator.pushNamed(
                            context,
                            WellnessCoachingCredentialsScreen.routeName,
                            arguments: const WellnessCoachingCredentialsParams(
                              isEdit: true,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _WellnessProfileTile(
                          icon: Icons.calendar_today_outlined,
                          title: 'Fees & availability',
                          subtitle: 'Manage coaching setup',
                          onTap: () => Navigator.pushNamed(
                            context,
                            WellnessCoachingSetupScreen.routeName,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _WellnessProfileTile(
                          icon: Icons.people_outline_rounded,
                          title: 'Help & support',
                          subtitle: 'Contact Zemyora',
                          onTap: () => Navigator.pushNamed(
                            context,
                            WellnessHelpSupportScreen.routeName,
                          ),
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
                          : () => _showSignOutSheet(context),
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

class _WellnessProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _WellnessProfileTile({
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
