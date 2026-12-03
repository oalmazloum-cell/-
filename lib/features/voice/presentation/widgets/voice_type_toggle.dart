import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../transactions/domain/ledger_transaction.dart';

/// Two buttons to pick "دين" (red) or "دفعة" (green).
class VoiceTypeToggle extends StatelessWidget {
  const VoiceTypeToggle({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final TxType? type;
  final ValueChanged<TxType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _option(TxType.debt, 'دين', AppColors.red)),
        const SizedBox(width: 10),
        Expanded(child: _option(TxType.payment, 'دفعة', AppColors.green)),
      ],
    );
  }

  Widget _option(TxType value, String label, Color color) {
    final selected = type == value;
    return OutlinedButton(
      onPressed: () => onChanged(value),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(kMinTapSize, 52),
        backgroundColor: selected ? color.withValues(alpha: 0.16) : null,
        foregroundColor: selected ? color : AppColors.textSecondary,
        side: BorderSide(color: selected ? color : AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
        textStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Text(label),
    );
  }
}
