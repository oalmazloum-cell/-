import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/ledger_transaction.dart';
import '../../domain/quantity.dart';

/// Short summary of a transaction: its items, its note, or its type.
String transactionTitle(LedgerTransaction tx) {
  if (tx.lines.isNotEmpty) {
    return tx.lines
        .map((l) => describeLine(l.quantity, l.unit, l.itemName))
        .join('، ');
  }
  if (tx.note.isNotEmpty) return tx.note;
  return tx.isDebt ? 'دين' : 'دفعة';
}

/// One row in a customer's history. Debts red, payments green.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.tx, this.onTap});

  final LedgerTransaction tx;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = tx.isDebt ? AppColors.red : AppColors.green;
    final sign = tx.isDebt ? '+' : '−';

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.small),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.small),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  tx.isDebt
                      ? Icons.shopping_bag_outlined
                      : Icons.payments_outlined,
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transactionTitle(tx),
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${tx.isDebt ? 'دين' : 'دفعة'} · '
                            '${formatRelative(tx.createdAt)}',
                            style: textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (tx.source == TxSource.voice) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.mic_none_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$sign${formatMoney(tx.amount)}',
                textDirection: TextDirection.ltr,
                style: textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
