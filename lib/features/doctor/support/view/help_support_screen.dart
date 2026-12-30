import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/support/view/contact_support_screen.dart';
import 'package:zemyora_doctor/features/doctor/support/view_model/help_support_view_model.dart';

class HelpSupportScreen extends StatefulWidget {
  static const routeName = '/HelpSupportScreen';

  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  late final HelpSupportViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HelpSupportViewModel();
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
                child: Consumer<HelpSupportViewModel>(
                  builder: (context, viewModel, _) {
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: viewModel.fetchTickets,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 30.h),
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
                                      'Help & support',
                                      style: TextStyle(
                                        fontSize: 21.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      "We're here to help",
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

                          // Need assistance hero card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFF284636),
                              borderRadius: BorderRadius.circular(20.r),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF284636)
                                      .withValues(alpha: 0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.help_outline_rounded,
                                      size: 22.sp,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Need assistance?',
                                            style: TextStyle(
                                              fontSize: 15.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            'Contact the Zemyora support team.',
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: Colors.white
                                                  .withValues(alpha: 0.82),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 14.h),
                                SizedBox(
                                  width: double.infinity,
                                  height: 44.h,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      await Navigator.pushNamed(
                                        context,
                                        ContactSupportScreen.routeName,
                                      );
                                      if (mounted) {
                                        _viewModel.fetchTickets();
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDCE8D6),
                                      foregroundColor: const Color(0xFF1E2421),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(22.r),
                                      ),
                                    ),
                                    child: Text(
                                      'Contact support',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),

                          Text(
                            'Frequently asked questions',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4F5A53),
                            ),
                          ),
                          SizedBox(height: 10.h),

                          // FAQ grouped card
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
                                viewModel.faqs.length,
                                (index) {
                                  final faq = viewModel.faqs[index];
                                  final isExpanded =
                                      viewModel.expandedIndex == index;
                                  return Column(
                                    children: [
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => viewModel.toggleFaq(index),
                                        child: Padding(
                                          padding: EdgeInsets.all(14.w),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 36.w,
                                                    height: 36.w,
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFEEF3EB),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10.r),
                                                    ),
                                                    child: Icon(
                                                      faq.icon,
                                                      size: 18.sp,
                                                      color: const Color(
                                                          0xFF395644),
                                                    ),
                                                  ),
                                                  SizedBox(width: 12.w),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          faq.question,
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: const Color(
                                                                0xFF1E2421),
                                                          ),
                                                        ),
                                                        SizedBox(height: 2.h),
                                                        Text(
                                                          faq.subtitle,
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
                                                    isExpanded
                                                        ? Icons
                                                            .keyboard_arrow_up_rounded
                                                        : Icons
                                                            .keyboard_arrow_down_rounded,
                                                    size: 20.sp,
                                                    color:
                                                        const Color(0xFF5D6660),
                                                  ),
                                                ],
                                              ),
                                              if (isExpanded) ...[
                                                SizedBox(height: 10.h),
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                      left: 48.w),
                                                  child: Text(
                                                    faq.answer,
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      color: const Color(
                                                          0xFF5C6B61),
                                                      height: 1.45,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (index < viewModel.faqs.length - 1)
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
                          SizedBox(height: 14.h),

                          // Recent support requests from GET /doctor/support/
                          if (viewModel.tickets.isNotEmpty) ...[
                            Text(
                              'Your support requests',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF4F5A53),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: viewModel.tickets.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 10.h),
                              itemBuilder: (_, idx) {
                                final ticket = viewModel.tickets[idx];
                                final isOpen =
                                    ticket.status.toUpperCase() == 'OPEN';
                                return Container(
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
                                          Expanded(
                                            child: Text(
                                              ticket.subject,
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E2421),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10.w,
                                              vertical: 3.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isOpen
                                                  ? const Color(0xFFF8EAD3)
                                                  : const Color(0xFFDCE8D6),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: Text(
                                              ticket.status,
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                fontWeight: FontWeight.w700,
                                                color: isOpen
                                                    ? const Color(0xFF8C561B)
                                                    : const Color(0xFF284233),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (ticket.message.isNotEmpty) ...[
                                        SizedBox(height: 4.h),
                                        Text(
                                          ticket.message,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: const Color(0xFF5C6B61),
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                      if (ticket.createdAt.isNotEmpty) ...[
                                        SizedBox(height: 6.h),
                                        Text(
                                          viewModel.formatTicketDate(
                                            ticket.createdAt,
                                          ),
                                          style: TextStyle(
                                            fontSize: 10.5.sp,
                                            color: const Color(0xFF7B837E),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: 14.h),
                          ],

                          // Need to report an issue note card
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
                                    Icons.help_outline_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF395644),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Need to report an issue?',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Include the affected booking or consultation ID, but avoid sensitive patient information.',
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
