import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money_format.dart';
import '../domain/ledger_transaction.dart';
import '../domain/quantity.dart';

/// Shows a transaction's details. Resolves to true if the user asked to
/// delete it.
Future<bool> showTransactionDetails(
  BuildContext context,
  LedgerTransaction tx,
) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.large)),
    ),
    builder: (_) => _DetailsSheet(tx: tx),
  );
  return result ?? false;
}

class _DetailsSheet extends StatelessWidget {
  const _DetailsSheet({required this.tx});

  final LedgerTransaction tx;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = tx.isDebt ? AppColors.red : AppColors.green;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tx.isDebt ? 'دين' : 'دفعة',
                  style: textTheme.titleLarge,
                ),
              ),
              Text(
                formatMoney(tx.amount),
                style: textTheme.headlineMedium?.copyWith(color: color),
              ),
            ],
          ),
          Text(
            '${formatDate(tx.createdAt)} · ${formatTime(tx.createdAt)}'
            '${tx.source == TxSource.voice ? ' · بالصوت' : ''}',
            style: textTheme.bodySmall,
          ),
          if (tx.lines.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (final line in tx.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        describeLine(line.quantity, line.unit, line.itemName),
                        style: textTheme.bodyLarge,
                      ),
                    ),
                    Text(formatMoney(line.total), style: textTheme.titleMedium),
                  ],
                ),
              ),
          ],
          if (tx.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('ملاحظة: ${tx.note}', style: textTheme.bodyLarge),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              side: const BorderSide(color: AppColors.red),
              minimumSize: const Size(kMinTapSize, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.medium),
              ),
            ),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('حذف العملية'),
          ),
        ],
      ),
    );
  }
}
