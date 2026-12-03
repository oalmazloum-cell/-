import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/validation_exception.dart';
import '../../../core/utils/number_parse.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/save_bar.dart';
import '../application/item_providers.dart';
import '../domain/item_input.dart';
import '../domain/shop_item.dart';
import 'widgets/aliases_field.dart';
import 'widgets/unit_selector.dart';

/// Add a new item, or edit [item] when given.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.item});

  final ShopItem? item;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _price = TextEditingController(
    text: widget.item == null ? '' : _formatPrice(widget.item!.price),
  );
  late String _unit = widget.item?.unit ?? commonUnits.first;
  late List<String> _aliases = [...?widget.item?.aliases];
  bool _saving = false;

  bool get _isEdit => widget.item != null;

  static String _formatPrice(double p) =>
      p == p.roundToDouble() ? p.toInt().toString() : p.toString();

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final input = ItemInput(
      name: _name.text,
      unit: _unit,
      price: parseAmount(_price.text) ?? 0,
      aliases: _aliases,
    );
    final repo = ref.read(itemRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final saved = _isEdit
          ? await repo.update(widget.item!.id, input)
          : await repo.add(input);
      messenger.showSnackBar(
        SnackBar(content: Text('تم حفظ الصنف: ${saved.name}')),
      );
      navigator.pop(saved);
    } on ValidationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'تعديل الصنف' : 'صنف جديد')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            LabeledField(
              label: 'اسم الصنف',
              child: TextFormField(
                controller: _name,
                autofocus: !_isEdit,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'مثال: دجاج'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'اكتب اسم الصنف' : null,
              ),
            ),
            LabeledField(
              label: 'الوحدة',
              child: UnitSelector(
                value: _unit,
                onChanged: (u) => setState(() => _unit = u),
              ),
            ),
            LabeledField(
              label: 'السعر لكل ${_unit.trim().isEmpty ? 'وحدة' : _unit}',
              child: TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: '0',
                  suffixText: '₪',
                ),
                validator: (v) {
                  final p = parseAmount(v ?? '');
                  if (p == null || p <= 0) return 'اكتب سعراً صحيحاً';
                  return null;
                },
              ),
            ),
            LabeledField(
              label: 'أسماء أخرى للصنف (اختياري)',
              child: AliasesField(
                aliases: _aliases,
                onChanged: (a) => setState(() => _aliases = a),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SaveBar(onPressed: _save, busy: _saving),
    );
  }
}
