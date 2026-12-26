import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MedicalRecordPermissionsScreen extends StatelessWidget {
  static const routeName = '/MedicalRecordPermissionsScreen';

  const MedicalRecordPermissionsScreen({super.key});

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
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
                                'Medical record permissions',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Clinical access overview',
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
                    SizedBox(height: 18.h),

                    // Info banner
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF2E7),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 1.h),
                            child: Icon(
                              Icons.lock_outline_rounded,
                              size: 19.sp,
                              color: const Color(0xFF283C30),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Access is limited to care needs',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  'Patient record access should be authorised and logged.',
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
                    SizedBox(height: 16.h),

                    // Permissions card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: const Color(0xFFE5EAE4),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          _PermissionRow(
                            icon: Icons.description_outlined,
                            title: 'Patient record access',
                            subtitle:
                                'View records for authorised consultations',
                            onTap: () =>
                                _showSnack(context, 'Patient record access'),
                          ),
                          const Divider(
                            height: 1,
                            indent: 58,
                            endIndent: 14,
                            color: Color(0xFFEDF1EC),
                          ),
                          _PermissionRow(
                            icon: Icons.verified_user_outlined,
                            title: 'Record sharing',
                            subtitle: 'Review patient consent and permissions',
                            onTap: () => _showSnack(context, 'Record sharing'),
                          ),
                          const Divider(
                            height: 1,
                            indent: 58,
                            endIndent: 14,
                            color: Color(0xFFEDF1EC),
                          ),
                          _PermissionRow(
                            icon: Icons.visibility_outlined,
                            title: 'Access activity',
                            subtitle: 'View audit events for permitted records',
                            onTap: () => _showSnack(context, 'Access activity'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PermissionRow({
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
