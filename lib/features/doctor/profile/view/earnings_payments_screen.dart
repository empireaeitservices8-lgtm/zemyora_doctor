import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/profile/view_model/earnings_payments_view_model.dart';

class EarningsPaymentsScreen extends StatefulWidget {
  static const routeName = '/EarningsPaymentsScreen';

  const EarningsPaymentsScreen({super.key});

  @override
  State<EarningsPaymentsScreen> createState() => _EarningsPaymentsScreenState();
}

class _EarningsPaymentsScreenState extends State<EarningsPaymentsScreen> {
  late final EarningsPaymentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EarningsPaymentsViewModel();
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
                child: Consumer<EarningsPaymentsViewModel>(
                  builder: (context, viewModel, _) {
                    return RefreshIndicator(
                      color: const Color(0xFF395644),
                      onRefresh: viewModel.fetchEarnings,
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
                                      'Earnings & payments',
                                      style: TextStyle(
                                        fontSize: 21.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E2421),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      viewModel.headerSubtitle,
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

                          // Net Earnings Hero Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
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
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        viewModel.periodHeading,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        viewModel.totalEarnings,
                                        style: TextStyle(
                                          fontSize: 30.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          height: 1.05,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        viewModel.heroFooter,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: Colors.white
                                              .withValues(alpha: 0.78),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 44.w,
                                  height: 44.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3A5A48),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    Icons.account_balance_wallet_outlined,
                                    size: 22.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Week / Month / Year segmented bar
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF2E8),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              children: [
                                _PeriodTab(
                                  label: 'Week',
                                  isSelected:
                                      viewModel.period == EarningsPeriod.week,
                                  onTap: () =>
                                      viewModel.setPeriod(EarningsPeriod.week),
                                ),
                                _PeriodTab(
                                  label: 'Month',
                                  isSelected:
                                      viewModel.period == EarningsPeriod.month,
                                  onTap: () =>
                                      viewModel.setPeriod(EarningsPeriod.month),
                                ),
                                _PeriodTab(
                                  label: 'Year',
                                  isSelected:
                                      viewModel.period == EarningsPeriod.year,
                                  onTap: () =>
                                      viewModel.setPeriod(EarningsPeriod.year),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 18.h),

                          // Weekly earnings chart card
                          Text(
                            viewModel.chartSectionTitle,
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E2421),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              14.w,
                              18.h,
                              14.w,
                              14.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(
                                color: const Color(0xFFE5EAE4),
                                width: 1,
                              ),
                            ),
                            child: viewModel.chartBars.isEmpty
                                ? Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 28.h),
                                    child: Center(
                                      child: Text(
                                        'No earnings data yet',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          color: const Color(0xFF7B837E),
                                        ),
                                      ),
                                    ),
                                  )
                                : viewModel.period == EarningsPeriod.year
                                    ? _YearlyMonthlyChart(
                                        bars: viewModel.chartBars,
                                      )
                                    : Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: viewModel.chartBars.map((bar) {
                                      return Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal:
                                                viewModel.chartBars.length > 5
                                                    ? 3.w
                                                    : 6.w,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                bar.amountText,
                                                style: TextStyle(
                                                  fontSize: viewModel
                                                              .chartBars.length >
                                                          5
                                                      ? 9.5.sp
                                                      : 10.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: bar.amountText == '–'
                                                      ? const Color(0xFF9AA39C)
                                                      : const Color(0xFF284233),
                                                ),
                                              ),
                                              SizedBox(height: 6.h),
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 250,
                                                ),
                                                height: 98.h * bar.ratio,
                                                decoration: BoxDecoration(
                                                  color: bar.isHighlighted
                                                      ? const Color(0xFF395644)
                                                      : bar.amountText == '–'
                                                          ? const Color(
                                                              0xFFE6EBE4)
                                                          : const Color(
                                                              0xFFD9E6D2),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          6.r),
                                                ),
                                              ),
                                              SizedBox(height: 8.h),
                                              Text(
                                                bar.label,
                                                style: TextStyle(
                                                  fontSize: 10.5.sp,
                                                  fontWeight: bar.isHighlighted
                                                      ? FontWeight.w700
                                                      : FontWeight.w400,
                                                  color: bar.isHighlighted
                                                      ? const Color(0xFF1E2421)
                                                      : const Color(0xFF6B736E),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),
                          SizedBox(height: 14.h),

                          // Pending settlement card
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
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 40.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8EAD3),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Icon(
                                    Icons.access_time_rounded,
                                    size: 20.sp,
                                    color: const Color(0xFF8C561B),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pending settlement',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E2421),
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        'Amount awaiting settlement',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: const Color(0xFF7B837E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  viewModel.pendingSettlementFormatted,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFA66B24),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),

                          // Payment history header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Payment history',
                                style: TextStyle(
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E2421),
                                ),
                              ),
                              Text(
                                'Recent transactions',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFF6B736E),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),

                          // Transactions list
                          if (viewModel.transactions.isEmpty)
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
                                  'No payment history yet',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: const Color(0xFF7B837E),
                                  ),
                                ),
                              ),
                            )
                          else
                            ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: viewModel.transactions.length,
                            separatorBuilder: (_, __) => SizedBox(height: 10.h),
                            itemBuilder: (_, index) {
                              final tx = viewModel.transactions[index];
                              return Container(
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
                                  children: [
                                    Container(
                                      width: 40.w,
                                      height: 40.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEEF3EB),
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      child: Icon(
                                        tx.isProcessing
                                            ? Icons.access_time_rounded
                                            : Icons
                                                .account_balance_wallet_outlined,
                                        size: 19.sp,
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
                                            tx.title,
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            '${tx.dateText} • ${tx.status}',
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: tx.isProcessing
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: tx.isProcessing
                                                  ? const Color(0xFFA66B24)
                                                  : const Color(0xFF7B837E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      tx.amount,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF284233),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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

class _YearlyMonthlyChart extends StatelessWidget {
  final List<EarningsBarData> bars;

  const _YearlyMonthlyChart({required this.bars});

  @override
  Widget build(BuildContext context) {
    const yLabels = ['₹30k', '₹20k', '₹10k', '₹0'];
    return Column(
      children: [
        SizedBox(
          height: 112.h,
          child: Stack(
            children: [
              // Horizontal grid lines + Y-axis labels
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: yLabels
                    .map(
                      (lbl) => Row(
                        children: [
                          SizedBox(
                            width: 30.w,
                            child: Text(
                              lbl,
                              style: TextStyle(
                                fontSize: 9.sp,
                                color: const Color(0xFF8A938C),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: const Color(0xFFEDF1EC),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
              // 12 vertical monthly bars
              Padding(
                padding: EdgeInsets.only(left: 34.w, bottom: 4.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: bars.map((bar) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                        child: Container(
                          height: 102.h * bar.ratio,
                          decoration: BoxDecoration(
                            color: bar.isHighlighted
                                ? const Color(0xFF395644)
                                : const Color(0xFFD9E6D2),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        Padding(
          padding: EdgeInsets.only(left: 34.w),
          child: Row(
            children: bars
                .map(
                  (bar) => Expanded(
                    child: Text(
                      bar.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 8.5.sp,
                        fontWeight: bar.isHighlighted
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: bar.isHighlighted
                            ? const Color(0xFF1E2421)
                            : const Color(0xFF7B837E),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _PeriodTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodTab({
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
