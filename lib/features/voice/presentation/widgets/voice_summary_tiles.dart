import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money_format.dart';
import '../../../transactions/domain/debt_draft.dart';
import '../../../transactions/domain/ledger_transaction.dart';
import '../../../transactions/domain/quantity.dart';

/// A read-only labeled box on the confirmation screen.
class SummaryBox extends StatelessWidget {
  const SummaryBox({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

/// "دين" / "دفعة" colored label.
class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final TxType type;

  @override
  Widget build(BuildContext context) {
    final debt = type == TxType.debt;
    final color = debt ? AppColors.red : AppColors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        debt ? 'دين' : 'دفعة',
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// One understood item: "½ كيلو خيار" and its total.
class SummaryLine extends StatelessWidget {
  const SummaryLine({super.key, required this.line});

  final DraftLine line;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final unpriced = line.price == 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.shopping_basket_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              describeLine(line.quantity, line.unit, line.itemName),
              style: textTheme.titleMedium,
            ),
          ),
          Text(
            unpriced ? 'السعر غير معروف' : formatMoney(line.total),
            style: textTheme.bodyMedium?.copyWith(
              color: unpriced ? AppColors.yellow : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A yellow note (missing info, unknown words…).
class VoiceNote extends StatelessWidget {
  const VoiceNote({
    super.key,
    required this.text,
    this.color = AppColors.yellow,
  });

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
