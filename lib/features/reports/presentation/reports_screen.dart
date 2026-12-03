import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/placeholder_screen.dart';

/// Reports tab (built in phase 8).
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Text('التقارير', style: Theme.of(context).textTheme.titleLarge),
          const Expanded(
            child: PlaceholderBody(
              icon: Icons.insert_chart_outlined_rounded,
              color: AppColors.green,
            ),
          ),
        ],
      ),
    );
  }
}
