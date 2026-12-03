import 'package:material_ui/material_ui.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/theme/app_theme.dart';

/// The four main action buttons on the home screen.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'دين جديد',
            icon: Icons.post_add_rounded,
            color: AppColors.red,
            route: AppRoutes.newDebt,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            label: 'دفعة',
            icon: Icons.payments_outlined,
            color: AppColors.blue,
            route: AppRoutes.payment,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            label: 'الزبائن',
            icon: Icons.people_outline_rounded,
            color: AppColors.purple,
            route: AppRoutes.customers,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            label: 'الأصناف',
            icon: Icons.inventory_2_outlined,
            color: AppColors.yellow,
            route: AppRoutes.items,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        onTap: () => Navigator.of(context).pushNamed(route),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.background, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
