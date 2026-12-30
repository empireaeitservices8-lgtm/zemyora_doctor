import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view/appointment_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/appointments/view_model/appointments_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/consultation_history_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';

class ConsultationHistoryScreen extends StatefulWidget {
  static const routeName = '/ConsultationHistoryScreen';

  final PatientItem patient;

  const ConsultationHistoryScreen({
    super.key,
    required this.patient,
  });

  @override
  State<ConsultationHistoryScreen> createState() =>
      _ConsultationHistoryScreenState();
}

class _ConsultationHistoryScreenState extends State<ConsultationHistoryScreen> {
  late final ConsultationHistoryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConsultationHistoryViewModel(patient: widget.patient);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchConsultations();
    });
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
                child: Consumer<ConsultationHistoryViewModel>(
                  builder: (context, viewModel, _) {
                    final visits = viewModel.visits;
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: viewModel.fetchConsultations,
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
                                        'Consultation history',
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

                            // All / Initial / Follow-up segmented tabs
                            Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDF2E8),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Row(
                                children: [
                                  _HistoryTabItem(
                                    label: 'All (${viewModel.allCount})',
                                    isSelected: viewModel.filter ==
                                        ConsultationHistoryFilter.all,
                                    onTap: () => viewModel.setFilter(
                                      ConsultationHistoryFilter.all,
                                    ),
                                  ),
                                  _HistoryTabItem(
                                    label:
                                        'Initial (${viewModel.initialCount})',
                                    isSelected: viewModel.filter ==
                                        ConsultationHistoryFilter.initial,
                                    onTap: () => viewModel.setFilter(
                                      ConsultationHistoryFilter.initial,
                                    ),
                                  ),
                                  _HistoryTabItem(
                                    label:
                                        'Follow-up (${viewModel.followUpCount})',
                                    isSelected: viewModel.filter ==
                                        ConsultationHistoryFilter.followUp,
                                    onTap: () => viewModel.setFilter(
                                      ConsultationHistoryFilter.followUp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.h),

                            if (viewModel.isLoading && visits.isEmpty) ...[
                              SizedBox(height: 80.h),
                              const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF395644),
                                ),
                              ),
                            ] else if (viewModel.errorMessage != null &&
                                visits.isEmpty) ...[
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
                                      onPressed: viewModel.fetchConsultations,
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
                            ] else if (visits.isEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 28.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5EAE4),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.event_note_outlined,
                                      size: 30.sp,
                                      color: const Color(0xFF8C9790),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      'No consultations found.',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: const Color(0xFF6B736E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: visits.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  final visit = visits[index];
                                  return GestureDetector(
                                    onTap: () {
                                      if (visit.id == null) return;
                                      Navigator.pushNamed(
                                        context,
                                        AppointmentDetailsScreen.routeName,
                                        arguments: AppointmentItem(
                                          id: visit.id,
                                          bookingId: visit.bookingCode,
                                          patientName: viewModel.patient.name,
                                          visitType: visit.visitTypeLabel,
                                          mode: visit.modeLabel,
                                          timeLabel: visit.formattedTime,
                                          country: viewModel.patient.country,
                                          age: viewModel.patient.age,
                                          gender: viewModel.patient.gender,
                                          status: visit.status.toUpperCase() ==
                                                  'COMPLETED'
                                              ? AppointmentStatus.completed
                                              : AppointmentStatus.upcoming,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(14.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                        border: Border.all(
                                          color: const Color(0xFFE5EAE4),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42.w,
                                            height: 42.w,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEEF3EB),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: Icon(
                                              visit.isAudio
                                                  ? Icons.call_outlined
                                                  : Icons.videocam_outlined,
                                              size: 20.sp,
                                              color: const Color(0xFF395644),
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        visit.formattedDate,
                                                        style: TextStyle(
                                                          fontSize: 13.5.sp,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: const Color(
                                                              0xFF1E2421),
                                                        ),
                                                      ),
                                                    ),
                                                    if (visit.statusLabel
                                                        .isNotEmpty) ...[
                                                      SizedBox(width: 8.w),
                                                      Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                          horizontal: 8.w,
                                                          vertical: 2.h,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: visit.status
                                                                      .toUpperCase() ==
                                                                  'COMPLETED'
                                                              ? const Color(
                                                                  0xFFECF2E7)
                                                              : const Color(
                                                                  0xFFF8EAD3),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            10.r,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          visit.statusLabel,
                                                          style: TextStyle(
                                                            fontSize: 10.sp,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: visit.status
                                                                        .toUpperCase() ==
                                                                    'COMPLETED'
                                                                ? const Color(
                                                                    0xFF284233)
                                                                : const Color(
                                                                    0xFF8C561B),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                SizedBox(height: 3.h),
                                                Text(
                                                  visit.subtitle,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    color:
                                                        const Color(0xFF7B837E),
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

class _HistoryTabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _HistoryTabItem({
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
              fontSize: 12.sp,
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
