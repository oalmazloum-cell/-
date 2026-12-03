import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/placeholder_screen.dart';

/// Items screen (built in phase 2).
class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'الأصناف',
      icon: Icons.inventory_2_outlined,
      color: AppColors.yellow,
    );
  }
}
