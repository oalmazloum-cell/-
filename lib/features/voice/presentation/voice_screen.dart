import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/placeholder_screen.dart';

/// Voice recording screen (built in phase 5).
class VoiceScreen extends StatelessWidget {
  const VoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'التسجيل بالصوت',
      icon: Icons.mic_none_rounded,
      color: AppColors.orange,
    );
  }
}
