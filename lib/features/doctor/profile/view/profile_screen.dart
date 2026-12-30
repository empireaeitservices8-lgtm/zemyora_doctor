import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/consultation_settings_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/earnings_payments_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/edit_profile_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/notification_preferences_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/privacy_security_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/professional_credentials_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view_model/profile_view_model.dart';
import 'package:zemyora_doctor/features/doctor/support/view/help_support_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isActive;

  const ProfileScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel();
    if (widget.isActive) {
      _viewModel.fetchProfile();
    }
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _viewModel.fetchProfile();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showSignOutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF7F7F1),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 26.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6DCD3),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 22.h),
              Container(
                width: 54.w,
                height: 54.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8E0E0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.logout_rounded,
                  size: 24.sp,
                  color: const Color(0xFFA63F39),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Sign out?',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Make sure your clinical drafts are saved before signing out.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF6B736E),
                  height: 1.45,
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: Color(0xFFDDE3DA),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: Text(
                          'Stay signed in',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E2421),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _viewModel.signOut(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA63F39),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: Text(
                          'Sign out',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<ProfileViewModel>(
        builder: (context, viewModel, _) {
          return RefreshIndicator(
            color: const Color(0xFF395644),
            onRefresh: viewModel.fetchProfile,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 108.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (viewModel.isLoading && viewModel.profile == null)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: const LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: Color(0xFFDCE5D8),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF395644),
                          ),
                        ),
                      ),
                    ),
                  Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Dark Forest-Green Doctor Hero Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF284636),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF284636).withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14.r),
                          child: viewModel.profilePhotoUrl != null
                              ? Image.network(
                                  viewModel.profilePhotoUrl!,
                                  width: 76.w,
                                  height: 92.h,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Image.asset(
                                    'assets/images/doctor_workspace.jpg',
                                    width: 76.w,
                                    height: 92.h,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Image.asset(
                                  'assets/images/doctor_workspace.jpg',
                                  width: 76.w,
                                  height: 92.h,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              viewModel.doctorName,
                              style: TextStyle(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              viewModel.specialization,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              viewModel.credentialsSummary,
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            GestureDetector(
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  EditProfileScreen.routeName,
                                );
                                if (mounted) {
                                  _viewModel.fetchProfile();
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 7.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE8D6),
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 14.sp,
                                      color: const Color(0xFF1E2421),
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'Edit profile',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // Professional practice section
                const _ProfileSectionLabel('Professional practice'),
                _ProfileGroupCard(
                  children: [
                    _ProfileMenuRow(
                      icon: Icons.verified_user_outlined,
                      title: 'Professional credentials',
                      subtitle: 'Qualifications, registration & licences',
                      onTap: () => Navigator.pushNamed(
                        context,
                        ProfessionalCredentialsScreen.routeName,
                      ),
                    ),
                    const _GroupDivider(),
                    _ProfileMenuRow(
                      icon: Icons.tune_rounded,
                      title: 'Consultation settings',
                      subtitle: viewModel.consultationSettingsSubtitle,
                      onTap: () async {
                        await Navigator.pushNamed(
                          context,
                          ConsultationSettingsScreen.routeName,
                        );
                        if (mounted) {
                          _viewModel.fetchProfile();
                        }
                      },
                    ),
                  ],
                ),
                SizedBox(height: 18.h),

                // Account preferences section
                const _ProfileSectionLabel('Account preferences'),
                _ProfileGroupCard(
                  children: [
                    _ProfileMenuRow(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'Bookings, reminders & alerts',
                      onTap: () => Navigator.pushNamed(
                        context,
                        NotificationPreferencesScreen.routeName,
                      ),
                    ),
                    const _GroupDivider(),
                    _ProfileMenuRow(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Earnings and Payments',
                      subtitle: 'Active payment history',
                      onTap: () => Navigator.pushNamed(
                        context,
                        EarningsPaymentsScreen.routeName,
                      ),
                    ),
                    const _GroupDivider(),
                    _ProfileMenuRow(
                      icon: Icons.lock_outline_rounded,
                      title: 'Privacy & security',
                      subtitle: 'Account access and data permissions',
                      onTap: () => Navigator.pushNamed(
                        context,
                        PrivacySecurityScreen.routeName,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),

                // Support section
                const _ProfileSectionLabel('Support'),
                _ProfileGroupCard(
                  children: [
                    _ProfileMenuRow(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & support',
                      subtitle: 'FAQs and contact support',
                      onTap: () => Navigator.pushNamed(
                        context,
                        HelpSupportScreen.routeName,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),

                // Sign out card
                GestureDetector(
                  onTap: () => _showSignOutSheet(context),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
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
                        Icon(
                          Icons.logout_rounded,
                          size: 20.sp,
                          color: const Color(0xFFA63F39),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'Sign out',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFA63F39),
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19.sp,
                          color: const Color(0xFFA63F39),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileSectionLabel extends StatelessWidget {
  final String text;

  const _ProfileSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF4F5A53),
        ),
      ),
    );
  }
}

class _ProfileGroupCard extends StatelessWidget {
  final List<Widget> children;

  const _ProfileGroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFE5EAE4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      indent: 58,
      endIndent: 14,
      color: Color(0xFFEDF1EC),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        child: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                size: 18.sp,
                color: const Color(0xFF395644),
              ),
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
                      fontSize: 11.sp,
                      color: const Color(0xFF7B837E),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 19.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}
