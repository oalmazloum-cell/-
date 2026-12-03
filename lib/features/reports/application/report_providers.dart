import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/clock.dart';
import '../../customers/application/customer_providers.dart';
import '../../customers/domain/customer.dart';
import '../../transactions/application/transaction_providers.dart';
import '../domain/report_period.dart';

/// "Now" for reports (overridable in tests).
final reportClockProvider = Provider<Clock>((ref) => systemClock);

class ReportPeriodNotifier extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() => ReportPeriod.today;

  void select(ReportPeriod period) => state = period;
}

final reportPeriodProvider =
    NotifierProvider<ReportPeriodNotifier, ReportPeriod>(
      ReportPeriodNotifier.new,
    );

/// Debts and payments of the selected period.
final periodSummaryProvider = StreamProvider.autoDispose<PeriodSummary>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final from = period.start(ref.watch(reportClockProvider)());
  return ref
      .watch(transactionRepositoryProvider)
      .watchSince(from)
      .map(summarize);
});

/// Customers who owe the most, largest balance first.
final topDebtorsProvider = Provider<List<Customer>>((ref) {
  final list = ref.watch(customersProvider).value ?? const [];
  return (list.where((c) => c.balance > 0).toList()
        ..sort((a, b) => b.balance.compareTo(a.balance)))
      .take(10)
      .toList();
});

/// Number of customers.
final customerCountProvider = Provider<int>(
  (ref) => ref.watch(customersProvider).value?.length ?? 0,
);
