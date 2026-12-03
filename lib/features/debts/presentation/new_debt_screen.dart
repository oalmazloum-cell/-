import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/placeholder_screen.dart';

/// New debt screen (built in phase 3).
class NewDebtScreen extends StatelessWidget {
  const NewDebtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'دين جديد',
      icon: Icons.post_add_rounded,
      color: AppColors.red,
    );
  }
}
