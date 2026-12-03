import 'package:material_ui/material_ui.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_logo.dart';

/// Logo, app name and the notifications button.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        const AppLogo(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('حسابي', style: textTheme.titleLarge?.copyWith(height: 1.2)),
              Text('محلات السلام', style: textTheme.bodySmall),
            ],
          ),
        ),
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.notifications),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceRaised,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.small),
            ),
          ),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
      ],
    );
  }
}
