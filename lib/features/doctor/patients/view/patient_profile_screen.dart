import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/consultation_history_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/medical_history_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/medical_reports_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patient_profile_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class PatientProfileScreen extends StatefulWidget {
  static const routeName = '/PatientProfileScreen';

  final PatientItem patient;

  const PatientProfileScreen({
    super.key,
    required this.patient,
  });

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  late final PatientProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PatientProfileViewModel(patient: widget.patient);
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
                child: Consumer<PatientProfileViewModel>(
                  builder: (context, viewModel, _) {
                    final enrichedPatient = viewModel.enrichedPatient;

                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: viewModel.fetchPatientDetail,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (viewModel.isLoading)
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
                                      'Patient profile',
                                      style: TextStyle(
                                        fontSize: 21.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      'Patient ID • ${viewModel.patientCode}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF6B736E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 18.h),

                          // Patient Summary Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(
                                color: const Color(0xFFE5EAE4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 64.w,
                                  height: 64.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDFECDB),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 36.sp,
                                    color: const Color(0xFF395644),
                                  ),
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        viewModel.fullName,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        viewModel.profileMeta,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: const Color(0xFF707873),
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          if (viewModel.visitLabel.isNotEmpty)
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 4.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFDCE8D6),
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                              ),
                                              child: Text(
                                                viewModel.visitLabel,
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF284233),
                                                ),
                                              ),
                                            ),
                                          Text(
                                            viewModel.flagEmoji,
                                            style: TextStyle(fontSize: 20.sp),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 12.h),

                          // Prakriti & Country chips
                          Row(
                            children: [
                              if (viewModel.prakriti.isNotEmpty) ...[
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCE8D6),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Text(
                                    'Prakriti: ${viewModel.prakriti}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF284233),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                              ],
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAEEE8),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  viewModel.country,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF4F5A53),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),

                          // Allergy Alert Banner
                          if (viewModel.hasAllergyAlert) ...[
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9E4E4),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                        Text(
                                          'Allergy alert',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF8C2B2B),
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          viewModel.allergiesBannerSubtitle,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: const Color(0xFF9C4545),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.h),
                          ],

                          // Overview / History / Vault segmented tabs
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF2E8),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              children: [
                                _ProfileSegmentTab(
                                  label: 'Overview',
                                  isSelected: viewModel.selectedTab ==
                                      PatientProfileTab.overview,
                                  onTap: () => viewModel
                                      .setTab(PatientProfileTab.overview),
                                ),
                                _ProfileSegmentTab(
                                  label: 'History',
                                  isSelected: viewModel.selectedTab ==
                                      PatientProfileTab.history,
                                  onTap: () => viewModel
                                      .setTab(PatientProfileTab.history),
                                ),
                                _ProfileSegmentTab(
                                  label: 'Vault',
                                  isSelected: viewModel.selectedTab ==
                                      PatientProfileTab.vault,
                                  onTap: () =>
                                      viewModel.setTab(PatientProfileTab.vault),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Tab content
                          if (viewModel.selectedTab ==
                              PatientProfileTab.overview) ...[
                            _ClinicalRecordCard(
                              icon: Icons.description_outlined,
                              title: 'Medical history',
                              subtitle: 'Conditions, vitals and lifestyle',
                              onTap: () => Navigator.pushNamed(
                                context,
                                MedicalHistoryScreen.routeName,
                                arguments: enrichedPatient,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            _ClinicalRecordCard(
                              icon: Icons.article_outlined,
                              title: 'Reports',
                              subtitle:
                                  '${viewModel.reportsCount} uploaded documents',
                              onTap: () => Navigator.pushNamed(
                                context,
                                MedicalReportsScreen.routeName,
                                arguments: enrichedPatient,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            _ClinicalRecordCard(
                              icon: Icons.access_time_rounded,
                              title: 'Consultation history',
                              subtitle:
                                  '${viewModel.completedAppointmentsCount} previous consultations',
                              onTap: () => Navigator.pushNamed(
                                context,
                                ConsultationHistoryScreen.routeName,
                                arguments: enrichedPatient,
                              ),
                            ),
                          ] else if (viewModel.selectedTab ==
                              PatientProfileTab.history) ...[
                            if (viewModel.consultations.isEmpty &&
                                viewModel.prescriptionsCount == 0)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: 28.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'No consultation history yet',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: const Color(0xFF7B837E),
                                    ),
                                  ),
                                ),
                              )
                            else ...[
                              ...viewModel.consultations.map((c) {
                                final isAudio =
                                    c.mode.toUpperCase() == 'AUDIO';
                                final dateLabel =
                                    PatientProfileViewModel.formatIsoDate(
                                  c.startAtUtc,
                                );
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: _ClinicalRecordCard(
                                    icon: isAudio
                                        ? Icons.call_outlined
                                        : Icons.videocam_outlined,
                                    title: PatientProfileViewModel
                                        .formatVisitType(c.visitType),
                                    subtitle:
                                        '${c.bookingCode}${dateLabel.isNotEmpty ? ' • $dateLabel' : ''}',
                                    onTap: () => showToast(
                                      'Opening ${c.bookingCode}',
                                    ),
                                  ),
                                );
                              }),
                              if (viewModel.prescriptionsCount > 0)
                                _ClinicalRecordCard(
                                  icon: Icons.medication_outlined,
                                  title: 'Issued prescriptions',
                                  subtitle:
                                      '${viewModel.prescriptionsCount} prescriptions on record',
                                  onTap: () => showToast(
                                    'Opening prescriptions',
                                  ),
                                ),
                            ],
                          ] else ...[
                            if (viewModel.vaultItems.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: 28.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'No documents in vault',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: const Color(0xFF7B837E),
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...viewModel.vaultItems.map((doc) {
                                final uploaded =
                                    PatientProfileViewModel.formatIsoDate(
                                  doc.uploadedAt,
                                );
                                final size = doc.formattedSize;
                                final meta = [
                                  if (uploaded.isNotEmpty) 'Uploaded $uploaded',
                                  if (size.isNotEmpty) size,
                                ].join(' • ');
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: _ClinicalRecordCard(
                                    icon: doc.isPdf
                                        ? Icons.picture_as_pdf_outlined
                                        : Icons.image_outlined,
                                    title: doc.title,
                                    subtitle: meta.isNotEmpty
                                        ? meta
                                        : doc.mimeType,
                                    onTap: () => showToast(
                                      'Opening ${doc.title}',
                                    ),
                                  ),
                                );
                              }),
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

class _ProfileSegmentTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProfileSegmentTab({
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
            style: TextStyle(
              fontSize: 12.5.sp,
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

class _ClinicalRecordCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ClinicalRecordCard({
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
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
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
