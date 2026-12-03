import 'package:material_ui/material_ui.dart';

import '../../../../core/text/arabic_normalizer.dart';
import '../../../../core/theme/app_theme.dart';

/// Lets the user add and remove alternative names for an item.
class AliasesField extends StatefulWidget {
  const AliasesField({
    super.key,
    required this.aliases,
    required this.onChanged,
  });

  final List<String> aliases;
  final ValueChanged<List<String>> onChanged;

  @override
  State<AliasesField> createState() => _AliasesFieldState();
}

class _AliasesFieldState extends State<AliasesField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final parts = _controller.text
        .split(RegExp(r'[,،]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty);
    final next = [...widget.aliases];
    for (final p in parts) {
      final exists = next.any((a) => normalizeArabic(a) == normalizeArabic(p));
      if (!exists) next.add(p);
    }
    _controller.clear();
    widget.onChanged(next);
  }

  void _remove(String alias) =>
      widget.onChanged([...widget.aliases]..remove(alias));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(),
                decoration: const InputDecoration(hintText: 'مثال: جاجة'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'إضافة اسم',
              onPressed: _add,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceRaised,
                foregroundColor: AppColors.yellow,
                side: const BorderSide(color: AppColors.border),
                minimumSize: const Size(52, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (widget.aliases.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final alias in widget.aliases)
                InputChip(
                  label: Text(alias),
                  onDeleted: () => _remove(alias),
                  deleteButtonTooltipMessage: 'حذف $alias',
                  backgroundColor: AppColors.surfaceRaised,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
