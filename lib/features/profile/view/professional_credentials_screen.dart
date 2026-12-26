import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/profile/view_model/professional_credentials_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class ProfessionalCredentialsScreen extends StatefulWidget {
  static const routeName = '/ProfessionalCredentialsScreen';

  const ProfessionalCredentialsScreen({super.key});

  @override
  State<ProfessionalCredentialsScreen> createState() =>
      _ProfessionalCredentialsScreenState();
}

class _ProfessionalCredentialsScreenState
    extends State<ProfessionalCredentialsScreen> {
  late final ProfessionalCredentialsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfessionalCredentialsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openSheetForIndex(BuildContext context, int index) {
    if (index == 0) {
      _showQualificationsSheet(context);
    } else if (index == 1) {
      _showMedicalRegistrationSheet(context);
    } else {
      _showInternationalCredentialsSheet(context);
    }
  }

  // 68A_Qualifications_Experience
  void _showQualificationsSheet(BuildContext context) {
    final clinicCtrl = TextEditingController(text: 'Zemyora Ayurveda Clinic');
    final expCtrl = TextEditingController(text: '12 years');
    final bioCtrl = TextEditingController(
      text: 'Ayurveda physician focused on personalised care and wellness.',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20.w,
          12.h,
          20.w,
          MediaQuery.of(ctx).viewInsets.bottom + 24.h,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHeader(
                  title: 'Qualifications & experience',
                  subtitle: 'Update your qualifications and practice',
                  onClose: () => Navigator.pop(ctx),
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        padding: EdgeInsets.zero,
                        label: 'Primary qualification',
                        initialValue: 'BAMS',
                        readOnly: true,
                        borderRadius: 12.r,
                        suffixWidget: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18.sp,
                          color: const Color(0xFF5D6660),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: CustomTextField(
                        padding: EdgeInsets.zero,
                        label: 'Additional qualifications',
                        initialValue: 'MD Ayurveda',
                        readOnly: true,
                        borderRadius: 12.r,
                        suffixWidget: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18.sp,
                          color: const Color(0xFF5D6660),
                        ),
                      ),
                    ),
                  ],
                ),
                CustomTextField(
                  label: 'Specialisation',
                  initialValue: 'Ayurveda physician',
                  readOnly: true,
                  borderRadius: 12.r,
                  suffixWidget: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18.sp,
                    color: const Color(0xFF5D6660),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Experience',
                        controller: expCtrl,
                        borderRadius: 12.r,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: CustomTextField(
                        label: 'Practice type',
                        initialValue: 'Clinic',
                        readOnly: true,
                        borderRadius: 12.r,
                        suffixWidget: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18.sp,
                          color: const Color(0xFF5D6660),
                        ),
                      ),
                    ),
                  ],
                ),
                CustomTextField(
                  label: 'Clinic / hospital',
                  controller: clinicCtrl,
                  borderRadius: 12.r,
                ),
                CustomTextField(
                  label: 'Professional biography',
                  controller: bioCtrl,
                  minLines: 3,
                  numberOfLines: 4,
                  borderRadius: 12.r,
                  contentPadding: EdgeInsets.all(12.w),
                ),
                SizedBox(height: 18.h),
                ZemyoraPrimaryButton(
                  text: 'Save details',
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Qualifications & experience updated'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 68B_Medical_Registration
  void _showMedicalRegistrationSheet(BuildContext context) {
    final regCtrl = TextEditingController();
    bool confirmed = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            12.h,
            20.w,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24.h,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetHeader(
                    title: 'Medical registration',
                    subtitle: 'Update your registration details',
                    onClose: () => Navigator.pop(sheetCtx),
                  ),
                  SizedBox(height: 14.h),
                  CustomTextField(
                    padding: EdgeInsets.zero,
                    label: 'Registration number',
                    hint: 'Enter registration ID',
                    controller: regCtrl,
                    borderRadius: 12.r,
                  ),
                  CustomTextField(
                    label: 'Registration council',
                    hint: 'Select council',
                    readOnly: true,
                    borderRadius: 12.r,
                    suffixWidget: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18.sp,
                      color: const Color(0xFF5D6660),
                    ),
                  ),
                  CustomTextField(
                    label: 'Validity (if applicable)',
                    hint: 'Select expiry date',
                    readOnly: true,
                    borderRadius: 12.r,
                    suffixWidget: Icon(
                      Icons.calendar_today_outlined,
                      size: 17.sp,
                      color: const Color(0xFF4F5A53),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _SheetUploadRow(
                    title: 'Registration certificate',
                    subtitle: 'Upload or replace document',
                    onTap: () {},
                  ),
                  SizedBox(height: 10.h),
                  _SheetUploadRow(
                    title: 'Qualification certificate',
                    subtitle: 'Upload or replace document',
                    onTap: () {},
                  ),
                  SizedBox(height: 12.h),
                  GestureDetector(
                    onTap: () => setSheetState(() => confirmed = !confirmed),
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF2E7),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20.w,
                            height: 20.w,
                            decoration: BoxDecoration(
                              color: confirmed
                                  ? const Color(0xFF395644)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(5.r),
                              border: Border.all(
                                color: const Color(0xFF395644),
                                width: 1.4,
                              ),
                            ),
                            child: confirmed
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
                                  'Declaration',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                Text(
                                  'I confirm these details are accurate and valid.',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: const Color(0xFF5C6B61),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ZemyoraPrimaryButton(
                    text: 'Save registration',
                    onPressed: confirmed
                        ? () {
                            Navigator.pop(sheetCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Medical registration updated'),
                              ),
                            );
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 68C_International_Credentials
  void _showInternationalCredentialsSheet(BuildContext context) {
    final licCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F7F1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20.w,
          12.h,
          20.w,
          MediaQuery.of(ctx).viewInsets.bottom + 24.h,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHeader(
                  title: 'International credentials',
                  subtitle: 'Manage authorised jurisdictions',
                  onClose: () => Navigator.pop(ctx),
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  padding: EdgeInsets.zero,
                  label: 'Country of practice',
                  initialValue: 'India',
                  readOnly: true,
                  borderRadius: 12.r,
                  suffixWidget: Icon(
                    Icons.language_rounded,
                    size: 19.sp,
                    color: const Color(0xFF4F5A53),
                  ),
                ),
                CustomTextField(
                  label: 'Authorised jurisdiction',
                  hint: 'Select jurisdiction',
                  readOnly: true,
                  borderRadius: 12.r,
                  suffixWidget: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18.sp,
                    color: const Color(0xFF5D6660),
                  ),
                ),
                CustomTextField(
                  label: 'Licence / authorisation',
                  hint: 'Enter relevant registration',
                  controller: licCtrl,
                  borderRadius: 12.r,
                ),
                SizedBox(height: 12.h),
                _SheetUploadRow(
                  title: 'Supporting document',
                  subtitle: 'Upload if applicable',
                  onTap: () {},
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8EAD3),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: 18.sp,
                        color: const Color(0xFF8C561B),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'International consultation guidelines',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7A4A16),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Ensure you hold the necessary authorisation. Consultation and prescribing are subject to applicable eligibility checks.',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xFF8A5A23),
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
                ZemyoraPrimaryButton(
                  text: 'Save credentials',
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('International credentials saved'),
                      ),
                    );
                  },
                ),
              ],
            ),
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
                child: Consumer<ProfessionalCredentialsViewModel>(
                  builder: (context, viewModel, _) {
                    return SingleChildScrollView(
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
                                      'Professional credentials',
                                      style: TextStyle(
                                        fontSize: 21.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      'Manage your practice information',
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

                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: const Color(0xFFE5EAE4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 1.h),
                                  child: Icon(
                                    Icons.verified_user_outlined,
                                    size: 20.sp,
                                    color: const Color(0xFF284233),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Professional details on file',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Keep your registration and authorisations up to date.',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: const Color(0xFF6B736E),
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),

                          Text(
                            'Professional record',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4F5A53),
                            ),
                          ),
                          SizedBox(height: 10.h),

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
                              children: List.generate(
                                viewModel.sections.length,
                                (index) {
                                  final sec = viewModel.sections[index];
                                  return Column(
                                    children: [
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () =>
                                            _openSheetForIndex(context, index),
                                        child: Padding(
                                          padding: EdgeInsets.all(14.w),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 36.w,
                                                height: 36.w,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFEEF3EB),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.r),
                                                ),
                                                child: Icon(
                                                  sec.icon,
                                                  size: 18.sp,
                                                  color:
                                                      const Color(0xFF395644),
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      sec.title,
                                                      style: TextStyle(
                                                        fontSize: 13.5.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                            0xFF1E2421),
                                                      ),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      sec.subtitle,
                                                      style: TextStyle(
                                                        fontSize: 11.sp,
                                                        color: const Color(
                                                            0xFF7B837E),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: 20.sp,
                                                color: const Color(0xFF5D6660),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (index < viewModel.sections.length - 1)
                                        const Divider(
                                          height: 1,
                                          indent: 58,
                                          endIndent: 14,
                                          color: Color(0xFFEDF1EC),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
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

class _SheetHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onClose;

  const _SheetHeader({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Container(
            width: 44.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: const Color(0xFFD6DCD3),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ),
        SizedBox(height: 14.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: const Color(0xFF6B736E),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onClose,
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
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetUploadRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetUploadRow({
    required this.title,
    required this.subtitle,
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
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
        ),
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
                Icons.file_upload_outlined,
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
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E2421),
                    ),
                  ),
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
              size: 18.sp,
              color: const Color(0xFF5D6660),
            ),
          ],
        ),
      ),
    );
  }
}
