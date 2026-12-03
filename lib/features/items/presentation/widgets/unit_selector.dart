import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/item_input.dart';

/// Choice chips for common units, plus "أخرى" to type a custom unit.
class UnitSelector extends StatefulWidget {
  const UnitSelector({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<UnitSelector> createState() => _UnitSelectorState();
}

class _UnitSelectorState extends State<UnitSelector> {
  late bool _custom =
      widget.value.isNotEmpty && !commonUnits.contains(widget.value);
  late final _controller = TextEditingController(
    text: _custom ? widget.value : '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      selectedColor: AppColors.yellow,
      backgroundColor: AppColors.surfaceRaised,
      side: const BorderSide(color: AppColors.border),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: selected ? AppColors.background : AppColors.textPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final unit in commonUnits)
              _chip(unit, !_custom && widget.value == unit, () {
                setState(() => _custom = false);
                widget.onChanged(unit);
              }),
            _chip('أخرى', _custom, () {
              setState(() => _custom = true);
              widget.onChanged(_controller.text);
            }),
          ],
        ),
        if (_custom) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: widget.onChanged,
            decoration: const InputDecoration(hintText: 'اكتب الوحدة'),
          ),
        ],
      ],
    );
  }
}
