import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/placeholder_screen.dart';

/// Payment screen (built in phase 3).
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'تسجيل دفعة',
      icon: Icons.payments_outlined,
      color: AppColors.blue,
    );
  }
}
