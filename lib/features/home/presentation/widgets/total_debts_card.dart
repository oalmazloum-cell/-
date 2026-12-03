import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_plural.dart';
import '../../../../core/utils/money_format.dart';
import '../../../customers/application/customer_providers.dart';

/// Gradient card showing the sum of all outstanding debts.
class TotalDebtsCard extends ConsumerWidget {
  const TotalDebtsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalDebtsProvider);
    final count = ref.watch(indebtedCountProvider);
    const onCard = AppColors.background;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.totalDebts,
        borderRadius: BorderRadius.circular(AppRadii.large),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, color: onCard),
              SizedBox(width: 8),
              Text(
                'مجموع الديون',
                style: TextStyle(
                  color: onCard,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              formatMoney(total),
              style: const TextStyle(
                color: onCard,
                fontSize: 40,
                height: 1.2,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            indebtedCustomersLabel(count),
            style: TextStyle(
              color: onCard.withValues(alpha: 0.75),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
