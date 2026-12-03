import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money_format.dart';
import '../../../customers/domain/customer.dart';
import '../../../customers/presentation/customer_picker_sheet.dart';

/// Card showing the chosen customer; tapping opens the customer picker.
class CustomerSelector extends StatelessWidget {
  const CustomerSelector({
    super.key,
    required this.customer,
    required this.onChanged,
    this.accent = AppColors.purple,
  });

  final Customer? customer;
  final ValueChanged<Customer> onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final c = customer;
    return Material(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        onTap: () async {
          final picked = await pickCustomer(context);
          if (picked != null) onChanged(picked);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            border: Border.all(
              color: c == null
                  ? accent.withValues(alpha: 0.6)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.person_outline_rounded, color: accent, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: c == null
                    ? Text('اختر الزبون', style: textTheme.titleMedium)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.displayName, style: textTheme.titleMedium),
                          Text(
                            'المتبقي: ${formatMoney(c.balance)}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
              ),
              const Icon(
                Icons.expand_more_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
