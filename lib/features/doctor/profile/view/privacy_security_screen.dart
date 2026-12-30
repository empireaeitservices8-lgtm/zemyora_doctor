import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/active_sessions_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view/medical_record_permissions_screen.dart';
import 'package:zemyora_doctor/features/doctor/profile/view_model/privacy_security_view_model.dart';

class PrivacySecurityScreen extends StatefulWidget {
  static const routeName = '/PrivacySecurityScreen';

  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  late final PrivacySecurityViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PrivacySecurityViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 30.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Privacy & security',
                                  style: TextStyle(
                                    fontSize: 21.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  'Manage access to your account and records',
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
                      SizedBox(height: 20.h),

                      const _SectionTitle('Account security'),
                      _SettingsGroup(
                        children: [
                          _SettingsRow(
                            icon: Icons.smartphone_rounded,
                            title: 'Active sessions',
                            subtitle: 'Review devices signed in to your account',
                            onTap: () => Navigator.pushNamed(
                              context,
                              ActiveSessionsScreen.routeName,
                            ),
                          ),
                          const _SettingsDivider(),
                          _SettingsRow(
                            icon: Icons.call_outlined,
                            title: 'Change mobile number',
                            subtitle: 'Verify a new number using OTP',
                            onTap: () =>
                                _showSnack(context, 'Change mobile number'),
                          ),
                        ],
                      ),
                      SizedBox(height: 18.h),

                      const _SectionTitle('Clinical data'),
                      _SettingsGroup(
                        children: [
                          _SettingsRow(
                            icon: Icons.verified_user_outlined,
                            title: 'Medical record permissions',
                            subtitle: 'Review authorised access and sharing',
                            onTap: () => Navigator.pushNamed(
                              context,
                              MedicalRecordPermissionsScreen.routeName,
                            ),
                          ),
                          const _SettingsDivider(),
                          _SettingsRow(
                            icon: Icons.visibility_outlined,
                            title: 'Access activity',
                            subtitle: 'Review clinical record access logs',
                            onTap: () => _showSnack(context, 'Access activity'),
                          ),
                        ],
                      ),
                      SizedBox(height: 18.h),

                      const _SectionTitle('Legal information'),
                      _SettingsGroup(
                        children: [
                          _SettingsRow(
                            icon: Icons.description_outlined,
                            title: 'Privacy policy',
                            subtitle: 'Read the platform privacy policy',
                            onTap: () => _showSnack(context, 'Privacy policy'),
                          ),
                          const _SettingsDivider(),
                          _SettingsRow(
                            icon: Icons.description_outlined,
                            title: 'Terms of use',
                            subtitle: 'Read the platform terms of use',
                            onTap: () => _showSnack(context, 'Terms of use'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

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

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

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

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsRow({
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
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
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
