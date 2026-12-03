import 'package:material_ui/material_ui.dart';

/// Full-width save button pinned to the bottom of a form screen.
class SaveBar extends StatelessWidget {
  const SaveBar({
    super.key,
    required this.onPressed,
    this.label = 'حفظ',
    this.busy = false,
    this.color,
    this.icon = Icons.check_rounded,
  });

  final VoidCallback onPressed;
  final String label;
  final bool busy;

  /// Button color; defaults to the theme's primary (green).
  final Color? color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: busy ? null : onPressed,
          style: color == null
              ? null
              : FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}
