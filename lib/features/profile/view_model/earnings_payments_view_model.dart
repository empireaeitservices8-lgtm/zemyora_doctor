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
  EarningsPeriod _period = EarningsPeriod.month;

  EarningsPeriod get period => _period;

  String get headerSubtitle => switch (_period) {
        EarningsPeriod.week => '21–27 December 2026',
        EarningsPeriod.month => 'December 2026',
        EarningsPeriod.year => 'January–December 2026',
      };

  String get heroFooter => switch (_period) {
        EarningsPeriod.week => '21–24 December • Week to date',
        EarningsPeriod.month => 'December 2026',
        EarningsPeriod.year => '2026 • Year to date',
      };

  String get periodHeading => switch (_period) {
        EarningsPeriod.week => 'Net earnings this week',
        EarningsPeriod.month => 'Net earnings this month',
        EarningsPeriod.year => 'Net earnings this year',
      };

  String get totalEarnings => switch (_period) {
        EarningsPeriod.week => '₹8,800',
        EarningsPeriod.month => '₹24,600',
        EarningsPeriod.year => '₹2,63,100',
      };

  String get chartSectionTitle => switch (_period) {
        EarningsPeriod.week => 'Daily earnings',
        EarningsPeriod.month => 'Weekly earnings',
        EarningsPeriod.year => 'Monthly earnings',
      };

  List<EarningsBarData> get chartBars => switch (_period) {
        EarningsPeriod.week => const [
            EarningsBarData(label: 'Mon', amountText: '₹1.8k', ratio: 0.64),
            EarningsBarData(label: 'Tue', amountText: '₹2.2k', ratio: 0.78),
            EarningsBarData(label: 'Wed', amountText: '₹2k', ratio: 0.70),
            EarningsBarData(
              label: 'Thu',
              amountText: '₹2.8k',
              ratio: 1.0,
              isHighlighted: true,
            ),
            EarningsBarData(label: 'Fri', amountText: '–', ratio: 0.05),
            EarningsBarData(label: 'Sat', amountText: '–', ratio: 0.05),
            EarningsBarData(label: 'Sun', amountText: '–', ratio: 0.05),
          ],
        EarningsPeriod.month => const [
            EarningsBarData(label: 'W1', amountText: '₹4.2k', ratio: 0.48),
            EarningsBarData(label: 'W2', amountText: '₹6.4k', ratio: 0.72),
            EarningsBarData(label: 'W3', amountText: '₹5.2k', ratio: 0.58),
            EarningsBarData(
              label: 'W4',
              amountText: '₹8.8k',
              ratio: 1.0,
              isHighlighted: true,
            ),
          ],
        EarningsPeriod.year => const [
            EarningsBarData(label: 'Jan', amountText: '', ratio: 0.56),
            EarningsBarData(label: 'Feb', amountText: '', ratio: 0.62),
            EarningsBarData(label: 'Mar', amountText: '', ratio: 0.66),
            EarningsBarData(label: 'Apr', amountText: '', ratio: 0.70),
            EarningsBarData(label: 'May', amountText: '', ratio: 0.74),
            EarningsBarData(label: 'Jun', amountText: '', ratio: 0.78),
            EarningsBarData(label: 'Jul', amountText: '', ratio: 0.80),
            EarningsBarData(label: 'Aug', amountText: '', ratio: 0.82),
            EarningsBarData(label: 'Sep', amountText: '', ratio: 0.76),
            EarningsBarData(label: 'Oct', amountText: '', ratio: 0.86),
            EarningsBarData(label: 'Nov', amountText: '', ratio: 0.88),
            EarningsBarData(
              label: 'Dec',
              amountText: '',
              ratio: 0.84,
              isHighlighted: true,
            ),
          ],
      };

  final List<PaymentTransactionItem> transactions = const [
    PaymentTransactionItem(
      title: 'Consultation ZM-3020',
      dateText: '24 Dec',
      status: 'Settled',
      amount: '₹600',
    ),
    PaymentTransactionItem(
      title: 'Consultation ZM-3018',
      dateText: '23 Dec',
      status: 'Settled',
      amount: '₹500',
    ),
    PaymentTransactionItem(
      title: 'Consultation ZM-3014',
      dateText: '22 Dec',
      status: 'Processing',
      amount: '₹600',
      isProcessing: true,
    ),
  ];

  void setPeriod(EarningsPeriod value) {
    if (_period == value) return;
    _period = value;
    notifyListeners();
  }
}
