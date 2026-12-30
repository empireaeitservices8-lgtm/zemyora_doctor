import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view_model/consultation_call_view_model.dart';
import 'package:zemyora_doctor/widgets/animated_success_emblem.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';

class LiveWorkspacePanel extends StatelessWidget {
  final ConsultationCallViewModel viewModel;

  const LiveWorkspacePanel({
    super.key,
    required this.viewModel,
  });

  void _showOptionPicker({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (ctx, index) {
                  final item = options[index];
                  final isSelected = item == selectedValue;
                  return ListTile(
                    title: Text(
                      item,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Color(0xFF395644),
                          )
                        : null,
                    onTap: () {
                      onSelected(item);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F1),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          SizedBox(height: 8.h),
          Container(
            width: 38.w,
            height: 3.5.h,
            decoration: BoxDecoration(
              color: const Color(0xFFD6DCD3),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
              child: _buildStepBody(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBody(BuildContext context) {
    if (viewModel.activeTab == LiveWorkspaceTab.prescription) {
      switch (viewModel.prescriptionStep) {
        case LivePrescriptionStep.addMedicine:
          return _buildAddMedicineStep(context);
        case LivePrescriptionStep.reviewAndSign:
          return _buildReviewAndSignStep(context);
        case LivePrescriptionStep.sent:
          return _buildPrescriptionSentStep(context);
        case LivePrescriptionStep.draft:
          return _buildDraftWorkspace(context);
      }
    }
    return _buildDraftWorkspace(context);
  }

  // 31B_Live_Add_Medicine 1
  Widget _buildAddMedicineStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: viewModel.backToDraft,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.only(top: 2.h, right: 8.w, bottom: 4.h),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 24.sp,
                  color: const Color(0xFF283C30),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add medicine',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Enter formulation and dosage',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF707873),
                    ),
                  ),
                ],
              ),
            ),
            _CloseCircleButton(onTap: viewModel.closeWorkspace),
          ],
        ),
        SizedBox(height: 12.h),

        CustomTextField(
          padding: EdgeInsets.zero,
          label: 'Medicine / formulation',
          labelStyle: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E2421),
          ),
          hint: 'Search or enter medicine',
          controller: viewModel.medNameController,
          onChanged: viewModel.onMedFormChanged,
          borderRadius: 12.r,
          suffixWidget: Icon(
            Icons.search_rounded,
            size: 18.sp,
            color: const Color(0xFF4F5A53),
          ),
        ),

        // Dose / unit & Frequency
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                padding: EdgeInsets.only(top: 10.h),
                label: 'Dose / unit',
                labelStyle: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
                hint: 'Enter dose',
                controller: viewModel.medDoseController,
                borderRadius: 12.r,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: CustomTextField(
                key: ValueKey('freq_${viewModel.medFrequency}'),
                padding: EdgeInsets.only(top: 10.h),
                label: 'Frequency',
                labelStyle: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
                hint: 'Select frequency',
                initialValue: viewModel.medFrequency,
                readOnly: true,
                borderRadius: 12.r,
                onClick: () => _showOptionPicker(
                  context: context,
                  title: 'Select frequency',
                  options: viewModel.frequencyOptions,
                  selectedValue: viewModel.medFrequency,
                  onSelected: viewModel.setMedFrequency,
                ),
                onSuffixTap: () => _showOptionPicker(
                  context: context,
                  title: 'Select frequency',
                  options: viewModel.frequencyOptions,
                  selectedValue: viewModel.medFrequency,
                  onSelected: viewModel.setMedFrequency,
                ),
                suffixWidget: Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: const Color(0xFF5D6660),
                ),
              ),
            ),
          ],
        ),

        // Timing & Duration
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                key: ValueKey('time_${viewModel.medTiming}'),
                padding: EdgeInsets.only(top: 10.h),
                label: 'Timing',
                labelStyle: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
                hint: 'Select timing',
                initialValue: viewModel.medTiming,
                readOnly: true,
                borderRadius: 12.r,
                onClick: () => _showOptionPicker(
                  context: context,
                  title: 'Select timing',
                  options: viewModel.timingOptions,
                  selectedValue: viewModel.medTiming,
                  onSelected: viewModel.setMedTiming,
                ),
                onSuffixTap: () => _showOptionPicker(
                  context: context,
                  title: 'Select timing',
                  options: viewModel.timingOptions,
                  selectedValue: viewModel.medTiming,
                  onSelected: viewModel.setMedTiming,
                ),
                suffixWidget: Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: const Color(0xFF5D6660),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: CustomTextField(
                padding: EdgeInsets.only(top: 10.h),
                label: 'Duration',
                labelStyle: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
                hint: 'Enter duration',
                controller: viewModel.medDurationController,
                borderRadius: 12.r,
              ),
            ),
          ],
        ),

        // Anupana & Route
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                key: ValueKey('anu_${viewModel.medAnupana}'),
                padding: EdgeInsets.only(top: 10.h),
                label: 'Anupana (optional)',
                labelStyle: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
                hint: 'Select adjuvant',
                initialValue: viewModel.medAnupana,
                readOnly: true,
                borderRadius: 12.r,
                onClick: () => _showOptionPicker(
                  context: context,
                  title: 'Select adjuvant (Anupana)',
                  options: viewModel.anupanaOptions,
                  selectedValue: viewModel.medAnupana,
                  onSelected: viewModel.setMedAnupana,
                ),
                onSuffixTap: () => _showOptionPicker(
                  context: context,
                  title: 'Select adjuvant (Anupana)',
                  options: viewModel.anupanaOptions,
                  selectedValue: viewModel.medAnupana,
                  onSelected: viewModel.setMedAnupana,
                ),
                suffixWidget: Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: const Color(0xFF5D6660),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: CustomTextField(
                key: ValueKey('route_${viewModel.medRoute}'),
                padding: EdgeInsets.only(top: 10.h),
                label: 'Route',
                labelStyle: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
                hint: 'Select route',
                initialValue: viewModel.medRoute,
                readOnly: true,
                borderRadius: 12.r,
                onClick: () => _showOptionPicker(
                  context: context,
                  title: 'Select route',
                  options: viewModel.routeOptions,
                  selectedValue: viewModel.medRoute,
                  onSelected: viewModel.setMedRoute,
                ),
                onSuffixTap: () => _showOptionPicker(
                  context: context,
                  title: 'Select route',
                  options: viewModel.routeOptions,
                  selectedValue: viewModel.medRoute,
                  onSelected: viewModel.setMedRoute,
                ),
                suffixWidget: Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: const Color(0xFF5D6660),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Text(
          'Enter exact directions for this patient.',
          style: TextStyle(
            fontSize: 11.sp,
            color: const Color(0xFF7B837E),
          ),
        ),
        SizedBox(height: 14.h),

        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: viewModel.canAddMedicine
                ? viewModel.saveMedicineToDraft
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF395644),
              disabledBackgroundColor: const Color(0xFFD6E0D2),
              foregroundColor: Colors.white,
              disabledForegroundColor: const Color(0xFF4F5D54),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
            child: Text(
              'Add to prescription',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 31D_Live_Review_And_Sign 1
  Widget _buildReviewAndSignStep(BuildContext context) {
    final patient = viewModel.patient;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: viewModel.backToDraft,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.only(top: 2.h, right: 8.w, bottom: 4.h),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 24.sp,
                  color: const Color(0xFF283C30),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Review prescription',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Review before signing and sending',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF707873),
                    ),
                  ),
                ],
              ),
            ),
            _CloseCircleButton(onTap: viewModel.closeWorkspace),
          ],
        ),
        SizedBox(height: 14.h),

        // Patient header card
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                patient.name,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                patient.profileMeta,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: const Color(0xFF707873),
                ),
              ),
              if (viewModel.diagnosisController.text.trim().isNotEmpty) ...[
                SizedBox(height: 6.h),
                Text(
                  'Diagnosis: ${viewModel.diagnosisController.text.trim()}',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF284233),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 10.h),

        // Medicines review list
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: viewModel.medicines.length,
          separatorBuilder: (_, __) => SizedBox(height: 10.h),
          itemBuilder: (_, index) {
            final med = viewModel.medicines[index];
            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}. ${med.name}',
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    med.summaryLine1,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF6B736E),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    med.summaryLine2,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF6B736E),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  GestureDetector(
                    onTap: () => viewModel.openAddMedicine(editIndex: index),
                    child: Text(
                      'Edit medicine',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF284233),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        SizedBox(height: 10.h),

        // Prescribing checks sage banner
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFECF2E7),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Prescribing checks',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Confirm medication, allergies and eligibility.',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: const Color(0xFF5C6B61),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),

        // Electronic signature approval checkbox card
        GestureDetector(
          onTap: viewModel.togglePrescriptionApproval,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: BoxDecoration(
                    color: viewModel.isPrescriptionApproved
                        ? const Color(0xFF395644)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: const Color(0xFF395644),
                      width: 1.4,
                    ),
                  ),
                  child: viewModel.isPrescriptionApproved
                      ? Icon(
                          Icons.check_rounded,
                          size: 14.sp,
                          color: Colors.white,
                        )
                      : null,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'I have reviewed and approve this prescription.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Electronic signature',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: const Color(0xFF707873),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 14.h),

        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: viewModel.isPrescriptionApproved &&
                    !viewModel.isSendingPrescription
                ? () => viewModel.signAndSendPrescription(context)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF395644),
              disabledBackgroundColor: const Color(0xFFD6E0D2),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
            child: viewModel.isSendingPrescription
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Sign & send to patient',
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // 31E_Live_Prescription_Sent 1
  Widget _buildPrescriptionSentStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prescription',
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Sent during consultation',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF707873),
                    ),
                  ),
                ],
              ),
            ),
            _CloseCircleButton(onTap: viewModel.closeWorkspace),
          ],
        ),
        SizedBox(height: 28.h),
        const AnimatedSuccessEmblem(
          size: 88,
          outerColor: Color(0xFFD9E7D2),
          innerColor: Color(0xFF284233),
        ),
        SizedBox(height: 16.h),
        Text(
          'Prescription sent!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E2421),
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            "The prescription is available in the patient's consultation records.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFF6B736E),
              height: 1.45,
            ),
          ),
        ),
        SizedBox(height: 28.h),
        GestureDetector(
          onTap: viewModel.openReviewAndSign,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 19.sp,
                  color: const Color(0xFF395644),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'View sent prescription',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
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
        ),
        SizedBox(height: 24.h),
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: viewModel.closeWorkspace,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF395644),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
            child: Text(
              'Return to call',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 31A / 31C_Live_Prescription_Draft 1
  Widget _buildDraftWorkspace(BuildContext context) {
    final hasMedicines = viewModel.medicines.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    switch (viewModel.activeTab) {
                      LiveWorkspaceTab.history => 'Patient history',
                      LiveWorkspaceTab.notes => 'Consultation notes',
                      LiveWorkspaceTab.prescription => 'Prescription',
                    },
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Draft • visible only to you',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF707873),
                    ),
                  ),
                ],
              ),
            ),
            _CloseCircleButton(onTap: viewModel.closeWorkspace),
          ],
        ),
        SizedBox(height: 12.h),

        // History / Notes / Prescription segmented tabs
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: const Color(0xFFEDF2E8),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              _WorkspaceTab(
                label: 'History',
                isSelected: viewModel.activeTab == LiveWorkspaceTab.history,
                onTap: () => viewModel.setWorkspaceTab(LiveWorkspaceTab.history),
              ),
              _WorkspaceTab(
                label: 'Notes',
                isSelected: viewModel.activeTab == LiveWorkspaceTab.notes,
                onTap: () => viewModel.setWorkspaceTab(LiveWorkspaceTab.notes),
              ),
              _WorkspaceTab(
                label: 'Prescription',
                isSelected:
                    viewModel.activeTab == LiveWorkspaceTab.prescription,
                onTap: () =>
                    viewModel.setWorkspaceTab(LiveWorkspaceTab.prescription),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        if (viewModel.activeTab == LiveWorkspaceTab.prescription) ...[
          // Warm amber allergy reminder banner
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8EAD3),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18.sp,
                  color: const Color(0xFF8C561B),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Review allergies and eligibility',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF7A4A16),
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Check the patient chart before signing.',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: const Color(0xFF8A5A23),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Medicines header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Medicines',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
              GestureDetector(
                onTap: () => viewModel.openAddMedicine(),
                child: Text(
                  '+ Add medicine',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF284233),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          if (!hasMedicines)
            GestureDetector(
              onTap: () => viewModel.openAddMedicine(),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: const Color(0xFFE5EAE4),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEEF3EB),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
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
                            'Add your first medicine',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Search or enter a formulation',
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
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: viewModel.medicines.length,
              separatorBuilder: (_, __) => SizedBox(height: 10.h),
              itemBuilder: (_, index) {
                final med = viewModel.medicines[index];
                return Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: const Color(0xFFE5EAE4),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: Icon(
                          Icons.description_outlined,
                          size: 19.sp,
                          color: const Color(0xFF395644),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              med.name,
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E2421),
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              med.summaryLine1,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xFF707873),
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              med.summaryLine2,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xFF707873),
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            viewModel.openAddMedicine(editIndex: index),
                        child: Padding(
                          padding: EdgeInsets.only(left: 8.w, top: 2.h),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 18.sp,
                            color: const Color(0xFF395644),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          // Diagnosis
          CustomTextField(
            label: 'Diagnosis',
            labelStyle: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E2421),
            ),
            hint: 'Enter clinical diagnosis...',
            controller: viewModel.diagnosisController,
            borderRadius: 12.r,
          ),

          // Additional instructions
          CustomTextField(
            label: 'Additional instructions (optional)',
            labelStyle: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E2421),
            ),
            hint: 'Add clinical instructions...',
            controller: viewModel.instructionsController,
            borderRadius: 12.r,
          ),
          SizedBox(height: 16.h),

          // Review prescription CTA
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: hasMedicines ? viewModel.openReviewAndSign : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF395644),
                disabledBackgroundColor: const Color(0xFFD6E0D2),
                foregroundColor: Colors.white,
                disabledForegroundColor: const Color(0xFF4F5D54),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: Text(
                'Review prescription',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ] else if (viewModel.activeTab == LiveWorkspaceTab.notes) ...[
          CustomTextField(
            padding: EdgeInsets.zero,
            label: 'Clinical notes',
            hint: 'Enter symptoms, observations, and plan...',
            controller: viewModel.notesController,
            minLines: 5,
            numberOfLines: 6,
            borderRadius: 14.r,
            contentPadding: EdgeInsets.all(14.w),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: viewModel.isSavingNotes
                  ? null
                  : viewModel.saveConsultationNotes,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF395644),
                disabledBackgroundColor:
                    const Color(0xFF395644).withValues(alpha: 0.55),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: viewModel.isSavingNotes
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Save notes',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: const Color(0xFFE5EAE4),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewModel.patient.prakriti.isNotEmpty
                      ? 'Prakriti: ${viewModel.patient.prakriti}'
                      : viewModel.patient.name,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF284233),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  [
                    if (viewModel.patient.lastConsultation.isNotEmpty)
                      'Last visit: ${viewModel.patient.lastConsultation}',
                    'Reports uploaded: ${viewModel.patient.reportsCount}',
                  ].join('\n'),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF5C6B61),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CloseCircleButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CloseCircleButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
        ),
        child: Icon(
          Icons.close_rounded,
          size: 18.sp,
          color: const Color(0xFF283C30),
        ),
      ),
    );
  }
}

class _WorkspaceTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _WorkspaceTab({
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
          duration: const Duration(milliseconds: 160),
          height: 32.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9.r),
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
