import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/medical_reports_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/medical_history_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';

class MedicalHistoryScreen extends StatefulWidget {
  static const routeName = '/MedicalHistoryScreen';

  final PatientItem patient;

  const MedicalHistoryScreen({
    super.key,
    required this.patient,
  });

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  late final MedicalHistoryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MedicalHistoryViewModel(patient: widget.patient);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchMedicalHistory();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showDetailSheet(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6DCD3),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                content.isNotEmpty ? content : 'No details reported.',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  color: const Color(0xFF4F5A53),
                  height: 1.5,
                ),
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
                child: Consumer<MedicalHistoryViewModel>(
                  builder: (context, viewModel, _) {
                    final patient = viewModel.patient;
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: viewModel.fetchMedicalHistory,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Medical history',
                                        style: TextStyle(
                                          fontSize: 21.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        viewModel.subtitle,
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

                            if (viewModel.isLoading &&
                                viewModel.medicalHistory == null) ...[
                              SizedBox(height: 80.h),
                              const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF395644),
                                ),
                              ),
                            ] else if (viewModel.errorMessage != null &&
                                viewModel.medicalHistory == null) ...[
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      viewModel.errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: const Color(0xFF5C6B61),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    ElevatedButton(
                                      onPressed: viewModel.fetchMedicalHistory,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF395644),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20.r),
                                        ),
                                      ),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Allergies alert banner
                              if (viewModel.showAllergyBanner) ...[
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9E4E4),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(top: 1.h),
                                        child: Icon(
                                          Icons.warning_amber_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF9E3434),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  'Allergies',
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        const Color(0xFF8C2B2B),
                                                  ),
                                                ),
                                                if (viewModel
                                                    .isAllergyVerified) ...[
                                                  SizedBox(width: 6.w),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 6.w,
                                                      vertical: 2.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFF8C2B2B),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        8.r,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      'Verified',
                                                      style: TextStyle(
                                                        fontSize: 9.5.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              viewModel.allergiesText,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF9C4545),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 14.h),
                              ],

                              if (viewModel.prakritiDisplay.isNotEmpty) ...[
                                _HistoryItemCard(
                                  icon: Icons.spa_outlined,
                                  title: 'Prakriti',
                                  subtitle: viewModel.prakritiDisplay,
                                  onTap: () => _showDetailSheet(
                                    context,
                                    'Prakriti',
                                    viewModel.prakritiDisplay,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                              ],

                              _HistoryItemCard(
                                icon: Icons.favorite_border_rounded,
                                title: 'Current concerns',
                                subtitle: viewModel.currentConcerns.isNotEmpty
                                    ? viewModel.currentConcerns
                                    : 'None reported',
                                onTap: () => _showDetailSheet(
                                  context,
                                  'Current concerns',
                                  viewModel.currentConcerns,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _HistoryItemCard(
                                icon: Icons.description_outlined,
                                title: 'Current medications',
                                subtitle:
                                    viewModel.currentMedications.isNotEmpty
                                        ? viewModel.currentMedications
                                        : 'None reported',
                                onTap: () => _showDetailSheet(
                                  context,
                                  'Current medications',
                                  viewModel.currentMedications,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _HistoryItemCard(
                                icon: Icons.monitor_heart_outlined,
                                title: 'Chronic conditions',
                                subtitle:
                                    viewModel.chronicConditions.isNotEmpty
                                        ? viewModel.chronicConditions
                                        : 'None reported',
                                onTap: () => _showDetailSheet(
                                  context,
                                  'Chronic conditions',
                                  viewModel.chronicConditions,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _HistoryItemCard(
                                icon: Icons.eco_outlined,
                                title: 'Lifestyle and diet',
                                subtitle: viewModel.lifestyleNotes.isNotEmpty
                                    ? viewModel.lifestyleNotes
                                    : 'None reported',
                                onTap: () => _showDetailSheet(
                                  context,
                                  'Lifestyle and diet',
                                  viewModel.lifestyleNotes,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _HistoryItemCard(
                                icon: Icons.article_outlined,
                                title: 'Medical reports',
                                subtitle:
                                    '${patient.reportsCount} files • review available',
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    MedicalReportsScreen.routeName,
                                    arguments: patient,
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HistoryItemCard({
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
        padding: EdgeInsets.all(14.w),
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
        child: Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3EB),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                size: 20.sp,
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
              size: 19.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}
