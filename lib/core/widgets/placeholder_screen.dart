import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Temporary empty screen used until each feature is built.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PlaceholderBody(icon: icon, color: color),
    );
  }
}

/// Centered icon + "coming soon" text, usable inside any scaffold.
class PlaceholderBody extends StatelessWidget {
  const PlaceholderBody({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.large),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, size: 44, color: color),
          ),
          const SizedBox(height: 20),
          Text('قريباً', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'هذه الشاشة قيد التجهيز',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
