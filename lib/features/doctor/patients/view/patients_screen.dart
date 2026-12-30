import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/patient_profile_screen.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';

class PatientsScreen extends StatefulWidget {
  final bool isActive;

  const PatientsScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  late final PatientsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PatientsViewModel();
    if (widget.isActive) {
      _viewModel.fetchPatients();
    }
  }

  @override
  void didUpdateWidget(covariant PatientsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _viewModel.fetchPatients();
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
      child: Consumer<PatientsViewModel>(
        builder: (context, viewModel, _) {
          final patients = viewModel.filteredPatients;

          return RefreshIndicator(
            color: const Color(0xFF395644),
            onRefresh: viewModel.fetchPatients,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 108.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text(
                  'Patients',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Your patient directory',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B736E),
                  ),
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  padding: EdgeInsets.zero,
                  label: 'Search patients',
                  labelStyle: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                  controller: viewModel.searchController,
                  hint: 'Name or patient ID',
                  borderRadius: 16.r,
                  onChanged: viewModel.onSearchChanged,
                  suffixWidget: Icon(
                    Icons.search_rounded,
                    size: 20.sp,
                    color: const Color(0xFF4F5A53),
                  ),
                ),
                SizedBox(height: 14.h),

                // Segmented tab bar
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF2E8),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    children: [
                      _PatientsTabItem(
                        label: 'All (${viewModel.allCount})',
                        isSelected:
                            viewModel.selectedFilter == PatientFilter.all,
                        onTap: () => viewModel.setFilter(PatientFilter.all),
                      ),
                      _PatientsTabItem(
                        label: 'Recent (${viewModel.recentCount})',
                        isSelected:
                            viewModel.selectedFilter == PatientFilter.recent,
                        onTap: () => viewModel.setFilter(PatientFilter.recent),
                      ),
                      _PatientsTabItem(
                        label: 'Follow-up (${viewModel.followUpCount})',
                        isSelected:
                            viewModel.selectedFilter == PatientFilter.followUp,
                        onTap: () =>
                            viewModel.setFilter(PatientFilter.followUp),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                if (viewModel.isLoading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 36.h),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF395644),
                      ),
                    ),
                  )
                else if (viewModel.errorMessage != null && patients.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 28.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          viewModel.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF8C2B2B),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        TextButton(
                          onPressed: viewModel.fetchPatients,
                          child: Text(
                            'Retry',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF395644),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (patients.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 36.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Center(
                      child: Text(
                        'No patients found',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          color: const Color(0xFF7B837E),
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: patients.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final patient = patients[index];
                      return _PatientDirectoryCard(
                        patient: patient,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            PatientProfileScreen.routeName,
                            arguments: patient,
                          );
                        },
                      );
                    },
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

class _PatientsTabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PatientsTabItem({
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

class _PatientDirectoryCard extends StatelessWidget {
  final PatientItem patient;
  final VoidCallback onTap;

  const _PatientDirectoryCard({
    required this.patient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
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
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: const Color(0xFFDFECDB),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: patient.showInitialsOnly
                  ? Text(
                      patient.initials,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF284233),
                      ),
                    )
                  : Icon(
                      Icons.person_rounded,
                      size: 26.sp,
                      color: const Color(0xFF395644),
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    patient.directorySubtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF707873),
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
