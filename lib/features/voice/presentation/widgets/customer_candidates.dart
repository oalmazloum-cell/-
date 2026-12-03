import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../customers/domain/customer.dart';

/// "أي زبون تقصد؟" — one button per customer matching the spoken name.
class CustomerCandidates extends StatelessWidget {
  const CustomerCandidates({
    super.key,
    required this.candidates,
    required this.onSelected,
  });

  final List<Customer> candidates;
  final ValueChanged<Customer> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'أي زبون تقصد؟',
          style: textTheme.titleMedium?.copyWith(color: AppColors.yellow),
        ),
        const SizedBox(height: 8),
        for (final c in candidates)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              onPressed: () => onSelected(c),
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                minimumSize: const Size(kMinTapSize, 52),
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
              ),
              icon: const Icon(Icons.person_outline_rounded),
              label: Text(c.displayName),
            ),
          ),
      ],
    );
  }
}
