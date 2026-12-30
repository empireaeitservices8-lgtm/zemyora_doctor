import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/profile/model/earnings_model.dart';
import 'package:zemyora_doctor/features/doctor/profile/repository/profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum EarningsPeriod { week, month, year }

class EarningsBarData {
  final String label;
  final String amountText;
  final double ratio;
  final bool isHighlighted;

  const EarningsBarData({
    required this.label,
    required this.amountText,
    required this.ratio,
    this.isHighlighted = false,
  });
}

class PaymentTransactionItem {
  final String title;
  final String dateText;
  final String status;
  final String amount;
  final bool isProcessing;

  const PaymentTransactionItem({
    required this.title,
    required this.dateText,
    required this.status,
    required this.amount,
    this.isProcessing = false,
  });
}

class EarningsPaymentsViewModel extends ViewModel {
  final ProfileRepository _repository;

  EarningsPeriod _period = EarningsPeriod.month;
  EarningsResponseModel? _earnings;
  String? _errorMessage;

  static final NumberFormat _inrFormat = NumberFormat('#,##,##0', 'en_IN');

  EarningsPaymentsViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository() {
    fetchEarnings();
  }

  EarningsPeriod get period => _period;
  String? get errorMessage => _errorMessage;

  String get _currencySymbol =>
      (_earnings?.currency.toUpperCase() == 'USD') ? '\$' : '₹';

  String _formatAmount(int amount) =>
      '$_currencySymbol${_inrFormat.format(amount)}';

  String _formatCompactAmount(int amount) {
    if (amount <= 0) return '–';
    if (amount >= 1000) {
      final k = amount / 1000.0;
      final str = k == k.roundToDouble()
          ? k.toInt().toString()
          : k.toStringAsFixed(1);
      return '$_currencySymbol${str}k';
    }
    return '$_currencySymbol$amount';
  }

  String get headerSubtitle {
    final now = DateTime.now();
    return switch (_period) {
      EarningsPeriod.week => 'This week • ${DateFormat('MMMM yyyy').format(now)}',
      EarningsPeriod.month => DateFormat('MMMM yyyy').format(now),
      EarningsPeriod.year => 'January–December ${now.year}',
    };
  }

  String get heroFooter {
    final now = DateTime.now();
    return switch (_period) {
      EarningsPeriod.week => 'Week to date',
      EarningsPeriod.month => DateFormat('MMMM yyyy').format(now),
      EarningsPeriod.year => '${now.year} • Year to date',
    };
  }

  String get periodHeading => switch (_period) {
        EarningsPeriod.week => 'Net earnings this week',
        EarningsPeriod.month => 'Net earnings this month',
        EarningsPeriod.year => 'Net earnings this year',
      };

  EarningsPeriodDataModel? get _activePeriodData => switch (_period) {
        EarningsPeriod.week => _earnings?.week,
        EarningsPeriod.month => _earnings?.month,
        EarningsPeriod.year => _earnings?.year,
      };

  String get totalEarnings =>
      _formatAmount(_activePeriodData?.netEarnings ?? 0);

  String get pendingSettlementFormatted =>
      _formatAmount(_earnings?.pendingSettlement ?? 0);

  String get chartSectionTitle => switch (_period) {
        EarningsPeriod.week => 'Daily earnings',
        EarningsPeriod.month => 'Weekly earnings',
        EarningsPeriod.year => 'Monthly earnings',
      };

  List<EarningsBarData> get chartBars {
    final points = _activePeriodData?.chart ?? const <EarningsChartPointModel>[];
    if (points.isEmpty) return const [];

    int maxAmount = 0;
    int maxIndex = -1;
    for (int i = 0; i < points.length; i++) {
      if (points[i].amount > maxAmount) {
        maxAmount = points[i].amount;
        maxIndex = i;
      }
    }

    // For Year view, highlight the latest non-zero month (e.g. Dec), else max
    int highlightIndex = maxIndex;
    if (_period == EarningsPeriod.year) {
      for (int i = points.length - 1; i >= 0; i--) {
        if (points[i].amount > 0) {
          highlightIndex = i;
          break;
        }
      }
    }

    final scaleMax = _period == EarningsPeriod.year
        ? (maxAmount > 30000 ? maxAmount : 30000)
        : (maxAmount > 0 ? maxAmount : 1);

    return List.generate(points.length, (i) {
      final p = points[i];
      final ratio = p.amount <= 0
          ? 0.05
          : (p.amount / scaleMax).clamp(0.08, 1.0);
      return EarningsBarData(
        label: p.label,
        amountText: _period == EarningsPeriod.year
            ? ''
            : _formatCompactAmount(p.amount),
        ratio: ratio,
        isHighlighted: i == highlightIndex && p.amount > 0,
      );
    });
  }

  List<PaymentTransactionItem> get transactions {
    final list = _earnings?.paymentHistory ?? const <PaymentHistoryItemModel>[];
    return list.map((tx) {
      final parsedDate = DateTime.tryParse(tx.date);
      final dateStr =
          parsedDate != null ? DateFormat('d MMM').format(parsedDate) : tx.date;
      return PaymentTransactionItem(
        title: tx.title,
        dateText: dateStr,
        status: tx.status,
        amount: _formatAmount(tx.amount),
        isProcessing: tx.status.toLowerCase() != 'settled',
      );
    }).toList();
  }

  Future<void> fetchEarnings() async {
    if (isLoading) return;
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getDoctorEarnings(
        onSuccess: (data) {
          _earnings = data;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load earnings.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setPeriod(EarningsPeriod value) {
    if (_period == value) return;
    _period = value;
    notifyListeners();
  }
}
