import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/view/booking_request_details_screen.dart';
import 'package:zemyora_doctor/features/doctor/booking_requests/view_model/booking_requests_view_model.dart';

class BookingRequestsScreen extends StatefulWidget {
  static const routeName = '/BookingRequestsScreen';

  const BookingRequestsScreen({super.key});

  @override
  State<BookingRequestsScreen> createState() => _BookingRequestsScreenState();
}

class _BookingRequestsScreenState extends State<BookingRequestsScreen> {
  late final BookingRequestsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingRequestsViewModel();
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
                child: Consumer<BookingRequestsViewModel>(
                  builder: (context, viewModel, _) {
                    final requests = viewModel.filteredRequests;

                    return SingleChildScrollView(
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
                                      'Booking requests',
                                      style: TextStyle(
                                        fontSize: 21.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      'Patient appointment requests',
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

                          // Summary info banner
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
                                  padding: EdgeInsets.only(top: 2.h),
                                  child: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 19.sp,
                                    color: const Color(0xFF283C30),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${viewModel.pendingCount} new requests',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        "Review the patient's preferred time and approve an available slot.",
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w400,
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

                          // Segmented tabs
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF2E8),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              children: [
                                _RequestTabItem(
                                  label: 'Pending',
                                  isSelected: viewModel.selectedTab ==
                                      BookingRequestStatus.pending,
                                  onTap: () => viewModel
                                      .setTab(BookingRequestStatus.pending),
                                ),
                                _RequestTabItem(
                                  label: 'Confirmed',
                                  isSelected: viewModel.selectedTab ==
                                      BookingRequestStatus.confirmed,
                                  onTap: () => viewModel
                                      .setTab(BookingRequestStatus.confirmed),
                                ),
                                _RequestTabItem(
                                  label: 'Declined',
                                  isSelected: viewModel.selectedTab ==
                                      BookingRequestStatus.declined,
                                  onTap: () => viewModel
                                      .setTab(BookingRequestStatus.declined),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 14.h),

                          // Request cards
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: requests.length,
                            separatorBuilder: (_, __) =>
                                SizedBox(height: 12.h),
                            itemBuilder: (context, index) {
                              final item = requests[index];
                              return _BookingRequestCard(
                                item: item,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    BookingRequestDetailsScreen.routeName,
                                    arguments: item,
                                  );
                                },
                              );
                            },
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

class _RequestTabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RequestTabItem({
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

class _BookingRequestCard extends StatelessWidget {
  final BookingRequestModel item;
  final VoidCallback onTap;

  const _BookingRequestCard({
    required this.item,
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
          borderRadius: BorderRadius.circular(18.r),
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
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54.w,
                  height: 54.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDFECDB),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 30.sp,
                    color: const Color(0xFF395644),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.patientName,
                        style: TextStyle(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        item.patientMeta,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: const Color(0xFF707873),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCE8D6),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          item.modeBadge,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF284233),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 19.sp,
                    color: const Color(0xFF5D6660),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: const Divider(height: 1, color: Color(0xFFEDF1EC)),
            ),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14.sp,
                  color: const Color(0xFF4F5A53),
                ),
                SizedBox(width: 6.w),
                Text(
                  item.shortDate,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E2421),
                  ),
                ),
                SizedBox(width: 42.w),
                Icon(
                  Icons.access_time_rounded,
                  size: 15.sp,
                  color: const Color(0xFF4F5A53),
                ),
                SizedBox(width: 6.w),
                Text(
                  '${item.requestedTime} IST',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E2421),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
