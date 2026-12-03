import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The "ح" logo badge on a green-to-blue gradient.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppGradients.logo,
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Text(
        'ح',
        style: TextStyle(
          fontSize: size * 0.55,
          height: 1.1,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
