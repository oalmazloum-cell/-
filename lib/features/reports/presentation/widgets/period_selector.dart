import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/report_period.dart';

/// اليوم / آخر 7 أيام / هذا الشهر.
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final p in ReportPeriod.values) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: () => onSelected(p),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(kMinTapSize, kMinTapSize),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                backgroundColor: p == selected
                    ? AppColors.green.withValues(alpha: 0.14)
                    : null,
                foregroundColor: p == selected
                    ? AppColors.green
                    : AppColors.textSecondary,
                side: BorderSide(
                  color: p == selected ? AppColors.green : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
              ),
              child: FittedBox(child: Text(p.label)),
            ),
          ),
          if (p != ReportPeriod.values.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
