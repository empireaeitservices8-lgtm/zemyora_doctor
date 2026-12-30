class EarningsResponseModel {
  final String currency;
  final int pendingSettlement;
  final EarningsPeriodDataModel week;
  final EarningsPeriodDataModel month;
  final EarningsPeriodDataModel year;
  final List<PaymentHistoryItemModel> paymentHistory;

  const EarningsResponseModel({
    required this.currency,
    required this.pendingSettlement,
    required this.week,
    required this.month,
    required this.year,
    required this.paymentHistory,
  });

  factory EarningsResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawHistory = json['payment_history'];
    final history = rawHistory is List
        ? rawHistory
            .whereType<Map>()
            .map((e) => PaymentHistoryItemModel.fromJson(e))
            .toList()
        : <PaymentHistoryItemModel>[];

    return EarningsResponseModel(
      currency: json['currency']?.toString() ?? 'INR',
      pendingSettlement: _parseInt(json['pending_settlement']),
      week: json['week'] is Map
          ? EarningsPeriodDataModel.fromJson(json['week'] as Map)
          : const EarningsPeriodDataModel(),
      month: json['month'] is Map
          ? EarningsPeriodDataModel.fromJson(json['month'] as Map)
          : const EarningsPeriodDataModel(),
      year: json['year'] is Map
          ? EarningsPeriodDataModel.fromJson(json['year'] as Map)
          : const EarningsPeriodDataModel(),
      paymentHistory: history,
    );
  }
}

class EarningsPeriodDataModel {
  final int netEarnings;
  final List<EarningsChartPointModel> chart;

  const EarningsPeriodDataModel({
    this.netEarnings = 0,
    this.chart = const [],
  });

  factory EarningsPeriodDataModel.fromJson(Map<dynamic, dynamic> json) {
    final rawChart = json['chart'];
    final points = rawChart is List
        ? rawChart
            .whereType<Map>()
            .map((e) => EarningsChartPointModel.fromJson(e))
            .toList()
        : <EarningsChartPointModel>[];

    return EarningsPeriodDataModel(
      netEarnings: _parseInt(json['net_earnings']),
      chart: points,
    );
  }
}

class EarningsChartPointModel {
  final String label;
  final int amount;

  const EarningsChartPointModel({
    required this.label,
    required this.amount,
  });

  factory EarningsChartPointModel.fromJson(Map<dynamic, dynamic> json) {
    return EarningsChartPointModel(
      label: json['label']?.toString() ?? '',
      amount: _parseInt(json['amount']),
    );
  }
}

class PaymentHistoryItemModel {
  final int? id;
  final String title;
  final String date;
  final String status;
  final int amount;
  final String currency;

  const PaymentHistoryItemModel({
    this.id,
    required this.title,
    required this.date,
    required this.status,
    required this.amount,
    required this.currency,
  });

  factory PaymentHistoryItemModel.fromJson(Map<dynamic, dynamic> json) {
    return PaymentHistoryItemModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      title: json['title']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      amount: _parseInt(json['amount']),
      currency: json['currency']?.toString() ?? 'INR',
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
