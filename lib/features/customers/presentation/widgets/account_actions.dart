import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Action buttons on the customer screen.
class AccountActions extends StatelessWidget {
  const AccountActions({
    super.key,
    required this.onAddDebt,
    required this.onAddPayment,
    required this.onCall,
    required this.onEdit,
    required this.onSettle,
  });

  final VoidCallback onAddDebt;
  final VoidCallback onAddPayment;

  /// Null when the customer has no phone number.
  final VoidCallback? onCall;
  final VoidCallback onEdit;

  /// Null when there is nothing to settle.
  final VoidCallback? onSettle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MainButton(
                label: 'إضافة دين',
                icon: Icons.post_add_rounded,
                color: AppColors.red,
                onPressed: onAddDebt,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MainButton(
                label: 'تسجيل دفعة',
                icon: Icons.payments_outlined,
                color: AppColors.blue,
                onPressed: onAddPayment,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _SmallButton(
                label: 'اتصال',
                icon: Icons.call_outlined,
                color: AppColors.green,
                onPressed: onCall,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SmallButton(
                label: 'تعديل',
                icon: Icons.edit_outlined,
                color: AppColors.purple,
                onPressed: onEdit,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SmallButton(
                label: 'تسوية الحساب',
                icon: Icons.task_alt_rounded,
                color: AppColors.yellow,
                onPressed: onSettle,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MainButton extends StatelessWidget {
  const _MainButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(kMinTapSize, 56),
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final c = enabled ? color : AppColors.textSecondary.withValues(alpha: 0.5);
    return Material(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadii.small),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.small),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: c),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: enabled ? AppColors.textPrimary : c,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
