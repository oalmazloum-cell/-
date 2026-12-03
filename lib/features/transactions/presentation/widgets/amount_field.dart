import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/number_parse.dart';

/// Money input that accepts Arabic digits.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.hint = '0',
    this.onChanged,
    this.validator,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  /// The parsed amount, or null when empty/invalid.
  static double? valueOf(TextEditingController c) => parseAmount(c.text);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(hintText: hint, suffixText: '₪'),
    );
  }
}
