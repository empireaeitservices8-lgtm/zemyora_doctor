import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/consultation/view_model/consultation_notes_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';
import 'package:zemyora_doctor/widgets/zemyora_background_widget.dart';

class ConsultationNotesScreen extends StatefulWidget {
  static const routeName = '/ConsultationNotesScreen';

  final PatientItem patient;

  const ConsultationNotesScreen({
    super.key,
    required this.patient,
  });

  @override
  State<ConsultationNotesScreen> createState() =>
      _ConsultationNotesScreenState();
}

class _ConsultationNotesScreenState extends State<ConsultationNotesScreen> {
  late final ConsultationNotesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConsultationNotesViewModel(patient: widget.patient);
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
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: ZemyoraBackgroundWidget(
          child: Consumer<ConsultationNotesViewModel>(
            builder: (context, viewModel, _) {
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 30.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top bar
                    SizedBox(
                      height: 44.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 40.w,
                                height: 40.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.chevron_left,
                                  size: 22.sp,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                            ),
                          ),
                          Text(
                            'Consultation notes',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      viewModel.subtitle,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6B736E),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFECDB),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Text(
                        viewModel.statusLabel,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF284233),
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),

                    CustomTextField(
                      padding: EdgeInsets.zero,
                      label: 'Chief complaint',
                      hint: 'Enter symptoms and patient concerns',
                      controller: viewModel.chiefComplaintController,
                      minLines: 3,
                      numberOfLines: 4,
                      borderRadius: 16.r,
                      contentPadding: EdgeInsets.all(14.w),
                    ),
                    CustomTextField(
                      padding: EdgeInsets.only(top: 16.h),
                      label: 'Clinical observations',
                      hint: 'Document clinical observations',
                      controller: viewModel.observationsController,
                      minLines: 3,
                      numberOfLines: 4,
                      borderRadius: 16.r,
                      contentPadding: EdgeInsets.all(14.w),
                    ),
                    CustomTextField(
                      padding: EdgeInsets.only(top: 16.h),
                      label: 'Assessment',
                      hint: 'Record assessment after consultation',
                      controller: viewModel.assessmentController,
                      minLines: 3,
                      numberOfLines: 4,
                      borderRadius: 16.r,
                      contentPadding: EdgeInsets.all(14.w),
                    ),
                    CustomTextField(
                      padding: EdgeInsets.only(top: 16.h),
                      label: 'Advice / next steps',
                      hint: 'Enter personalized advice',
                      controller: viewModel.adviceController,
                      minLines: 3,
                      numberOfLines: 4,
                      borderRadius: 16.r,
                      contentPadding: EdgeInsets.all(14.w),
                    ),
                    SizedBox(height: 28.h),

                    ZemyoraPrimaryButton(
                      text: 'Save consultation notes',
                      onPressed: () => viewModel.saveNotes(context),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
