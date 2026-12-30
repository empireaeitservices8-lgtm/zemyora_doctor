import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/view_model/booking_request_details_view_model.dart';
import 'package:zemyora_doctor/features/doctor/patients/view/patient_profile_screen.dart';

class BookingRequestDetailsScreen extends StatefulWidget {
  static const routeName = '/BookingRequestDetailsScreen';

  final BookingRequestModel request;

  const BookingRequestDetailsScreen({
    super.key,
    required this.request,
  });

  @override
  State<BookingRequestDetailsScreen> createState() =>
      _BookingRequestDetailsScreenState();
}

class _BookingRequestDetailsScreenState
    extends State<BookingRequestDetailsScreen> {
  late final BookingRequestDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingRequestDetailsViewModel(request: widget.request);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _viewModel.selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      _viewModel.setDate(picked);
    }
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
                child: Consumer<BookingRequestDetailsViewModel>(
                  builder: (context, viewModel, _) {
                    final req = viewModel.request;

                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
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
                                            'Booking request',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Request #${req.requestId}',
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
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                        ),
                                        child: Icon(
                                          Icons.person_rounded,
                                          size: 34.sp,
                                          color: const Color(0xFF395644),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              req.patientName,
                                              style: TextStyle(
                                                fontSize: 15.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              req.patientMeta,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: const Color(0xFF707873),
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 10.w,
                                                    vertical: 4.h,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFF8EAD3),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12.r),
                                                  ),
                                                  child: Text(
                                                    'Pending approval',
                                                    style: TextStyle(
                                                      fontSize: 11.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                          0xFF8C561B),
                                                    ),
                                                  ),
                                                ),
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.pushNamed(
                                                      context,
                                                      PatientProfileScreen
                                                          .routeName,
                                                      arguments:
                                                          req.toPatientItem(),
                                                    );
                                                  },
                                                  child: Text(
                                                    'View profile ›',
                                                    style: TextStyle(
                                                      fontSize: 11.5.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                          0xFF284233),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 18.h),

                                // Patient's request section
                                Text(
                                  "Patient's request",
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 10.h),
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            size: 16.sp,
                                            color: const Color(0xFF395644),
                                          ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            req.fullDate,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time_rounded,
                                            size: 16.sp,
                                            color: const Color(0xFF395644),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: Text(
                                              req.requestedRange,
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                          ),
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
                                              req.modeBadge,
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF284233),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 10.h),
                                        child: const Divider(
                                          height: 1,
                                          color: Color(0xFFEDF1EC),
                                        ),
                                      ),
                                      Text(
                                        'Reason for visit',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: const Color(0xFF707873),
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        req.reasonForVisit,
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 18.h),

                                // Schedule consultation header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Schedule consultation',
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                    Text(
                                      '30 min',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: const Color(0xFF6B736E),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),

                                // Date picker box
                                GestureDetector(
                                  onTap: () => _pickDate(context),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 14.h,
                                    ),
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
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 18.sp,
                                          color: const Color(0xFF395644),
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Text(
                                            viewModel.formattedSelectedDate,
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF5D6660),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16.h),

                                // Available time slots header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Available time slots',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                    Text(
                                      'IST (UTC+05:30)',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: const Color(0xFF6B736E),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),

                                // 3x2 Time slots grid
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    mainAxisSpacing: 10.h,
                                    crossAxisSpacing: 10.w,
                                    childAspectRatio: 2.25,
                                  ),
                                  itemCount: viewModel.timeSlots.length,
                                  itemBuilder: (context, index) {
                                    final slot = viewModel.timeSlots[index];
                                    final isSelected =
                                        viewModel.selectedSlot == slot.label;
                                    final isUnavailable = !slot.isAvailable;

                                    return GestureDetector(
                                      onTap: () => viewModel.selectSlot(slot),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? const Color(0xFF395644)
                                              : isUnavailable
                                                  ? const Color(0xFFE9EFE6)
                                                  : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                          border: Border.all(
                                            color: isSelected
                                                ? const Color(0xFF395644)
                                                : const Color(0xFFE5EAE4),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          slot.label,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? Colors.white
                                                : isUnavailable
                                                    ? const Color(0xFF8C968F)
                                                    : const Color(0xFF1E2421),
                                            decoration: isUnavailable
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 12.h),

                                // Slot legend
                                Row(
                                  children: [
                                    _SlotLegendItem(
                                      color: const Color(0xFF395644),
                                      label: 'Selected',
                                    ),
                                    SizedBox(width: 18.w),
                                    _SlotLegendItem(
                                      color: Colors.white,
                                      borderColor: const Color(0xFF8C968F),
                                      label: 'Available',
                                    ),
                                    SizedBox(width: 18.w),
                                    _SlotLegendItem(
                                      color: const Color(0xFFD2DBD0),
                                      label: 'Unavailable',
                                    ),
                                  ],
                                ),
                                SizedBox(height: 14.h),

                                // Dynamic match / alternative-time banner
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: viewModel.matchesRequestedTime
                                        ? const Color(0xFFECF2E7)
                                        : const Color(0xFFF8EAD3),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        viewModel.matchesRequestedTime
                                            ? Icons.check_rounded
                                            : Icons.access_time_rounded,
                                        size: 20.sp,
                                        color: viewModel.matchesRequestedTime
                                            ? const Color(0xFF284233)
                                            : const Color(0xFF8C561B),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              viewModel.matchesRequestedTime
                                                  ? "Matches patient's requested time"
                                                  : 'Different time selected',
                                              style: TextStyle(
                                                fontSize: 12.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: viewModel
                                                        .matchesRequestedTime
                                                    ? const Color(0xFF283C30)
                                                    : const Color(0xFF7A4A16),
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              viewModel.matchesRequestedTime
                                                  ? 'Schedule this slot and notify the patient.'
                                                  : 'The patient must accept the proposed time.',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: viewModel
                                                        .matchesRequestedTime
                                                    ? const Color(0xFF5C6B61)
                                                    : const Color(0xFF8A5A23),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Decline + Schedule buttons
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 50.h,
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        viewModel.declineRequest(context),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFB4534D),
                                        width: 1,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(25.r),
                                      ),
                                    ),
                                    child: Text(
                                      'Decline',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFA63F39),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: SizedBox(
                                  height: 50.h,
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        viewModel.scheduleConsultation(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF395644),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(25.r),
                                      ),
                                    ),
                                    child: Text(
                                      viewModel.matchesRequestedTime
                                          ? 'Schedule'
                                          : 'Propose time',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _SlotLegendItem extends StatelessWidget {
  final Color color;
  final Color? borderColor;
  final String label;

  const _SlotLegendItem({
    required this.color,
    this.borderColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: borderColor != null
                ? Border.all(color: borderColor!, width: 1)
                : null,
          ),
        ),
        SizedBox(width: 5.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: const Color(0xFF6B736E),
          ),
        ),
      ],
    );
  }
}
