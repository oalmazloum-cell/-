import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/debt_draft.dart';
import '../../domain/quantity.dart';

/// One chosen item with ➖ quantity ➕ controls and its line total.
class DraftLineTile extends StatelessWidget {
  const DraftLineTile({
    super.key,
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
  });

  final DraftLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.itemName, style: textTheme.titleMedium),
                Text(
                  '${formatMoney(line.price)} لكل ${line.unit}',
                  style: textTheme.bodySmall,
                ),
                Text(
                  formatMoney(line.total),
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.red,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: 'إنقاص ${line.itemName}',
            onPressed: onDecrement,
          ),
          SizedBox(
            width: 64,
            child: Column(
              children: [
                Text(
                  formatQuantity(line.quantity),
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(line.unit, style: textTheme.bodySmall),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: 'زيادة ${line.itemName}',
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceRaised,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size(kMinTapSize, kMinTapSize),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
      ),
      icon: Icon(icon),
    );
  }
}
