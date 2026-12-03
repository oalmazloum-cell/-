import 'package:material_ui/material_ui.dart';

/// Full-width save button pinned to the bottom of a form screen.
class SaveBar extends StatelessWidget {
  const SaveBar({
    super.key,
    required this.onPressed,
    this.label = 'حفظ',
    this.busy = false,
  });

  final VoidCallback onPressed;
  final String label;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: FilledButton.icon(
        onPressed: busy ? null : onPressed,
        icon: const Icon(Icons.check_rounded),
        label: Text(label),
      ),
    );
  }
}
