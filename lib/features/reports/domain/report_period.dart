import '../../transactions/domain/ledger_transaction.dart';

enum ReportPeriod {
  today('اليوم'),
  week('آخر 7 أيام'),
  month('هذا الشهر');

  const ReportPeriod(this.label);

  final String label;

  /// First moment included in the period (local time).
  DateTime start(DateTime now) => switch (this) {
    ReportPeriod.today => DateTime(now.year, now.month, now.day),
    ReportPeriod.week => DateTime(now.year, now.month, now.day - 6),
    ReportPeriod.month => DateTime(now.year, now.month),
  };
}

/// Debts and payments recorded in a period.
class PeriodSummary {
  const PeriodSummary({
    required this.debts,
    required this.payments,
    required this.debtCount,
    required this.paymentCount,
  });

  static const empty = PeriodSummary(
    debts: 0,
    payments: 0,
    debtCount: 0,
    paymentCount: 0,
  );

  /// New purchases on credit.
  final double debts;

  /// Money collected.
  final double payments;
  final int debtCount;
  final int paymentCount;

  /// How much the total owed grew (negative when it shrank).
  double get net => roundMoney(debts - payments);
}

PeriodSummary summarize(Iterable<LedgerTransaction> transactions) {
  var debts = 0.0;
  var payments = 0.0;
  var debtCount = 0;
  var paymentCount = 0;
  for (final t in transactions) {
    if (t.deleted) continue;
    if (t.isDebt) {
      debts += t.amount;
      debtCount++;
    } else {
      payments += t.amount;
      paymentCount++;
    }
  }
  return PeriodSummary(
    debts: roundMoney(debts),
    payments: roundMoney(payments),
    debtCount: debtCount,
    paymentCount: paymentCount,
  );
}
