import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/validation_exception.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../public_ledger/presentation/customer_link_card.dart';
import '../../transactions/application/ledger_service.dart';
import '../../transactions/application/transaction_providers.dart';
import '../../transactions/domain/ledger_transaction.dart';
import '../../transactions/presentation/transaction_details_sheet.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import '../application/customer_providers.dart';
import '../domain/customer.dart';
import 'customer_form_screen.dart';
import 'widgets/account_actions.dart';
import 'widgets/balance_header.dart';

/// One customer's account: balance, actions and history.
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerByIdProvider(customerId));
    final customer = customerAsync.value;
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(),
        body: customerAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.person_off_outlined,
                title: 'الزبون غير موجود',
              ),
      );
    }
    final transactions = ref.watch(customerTransactionsProvider(customerId));

    return Scaffold(
      appBar: AppBar(title: Text(customer.displayName)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          BalanceHeader(customer: customer),
          const SizedBox(height: 16),
          AccountActions(
            onAddDebt: () =>
                Navigator.of(context)
                    .pushNamed(AppRoutes.newDebt, arguments: customer.id),
            onAddPayment: () =>
                Navigator.of(context)
                    .pushNamed(AppRoutes.payment, arguments: customer.id),
            onCall: customer.phone.isEmpty
                ? null
                : () => _call(context, customer.phone),
            onEdit: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CustomerFormScreen(customer: customer),
              ),
            ),
            onSettle: customer.balance > 0
                ? () => _settle(context, ref, customer)
                : null,
          ),
          const SizedBox(height: 16),
          CustomerLinkCard(customer: customer),
          const SizedBox(height: 22),
          Text('سجل العمليات', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          ...transactions.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) => [Text('$e')],
            data: (list) => list.isEmpty
                ? [
                    const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'لا يوجد عمليات بعد',
                    ),
                  ]
                : [
                    for (final tx in list) ...[
                      TransactionTile(
                        tx: tx,
                        onTap: () => _openDetails(context, ref, tx),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
          ),
        ],
      ),
    );
  }

  Future<void> _call(BuildContext context, String phone) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تعذّر فتح الاتصال')),
      );
    }
  }

  Future<void> _settle(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      message:
          'سيتم تسجيل دفعة بقيمة ${formatMoney(customer.balance)} '
          'ويصبح حساب ${customer.name} صفراً.',
      confirmLabel: 'تسوية',
      confirmColor: AppColors.green,
    );
    if (!confirmed) return;
    try {
      await ref.read(ledgerServiceProvider).settleAccount(customer.id);
      messenger.showSnackBar(
        SnackBar(content: Text('تمت تسوية حساب ${customer.name}')),
      );
    } on ValidationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _openDetails(
    BuildContext context,
    WidgetRef ref,
    LedgerTransaction tx,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final wantsDelete = await showTransactionDetails(context, tx);
    if (!wantsDelete || !context.mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      message: 'سيتم حذف ${describeTransaction(tx)} من حساب الزبون.',
      confirmLabel: 'حذف',
    );
    if (!confirmed) return;
    await ref.read(ledgerServiceProvider).deleteTransaction(tx.id);
    messenger.showSnackBar(const SnackBar(content: Text('تم حذف العملية')));
  }
}
