import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/validation_exception.dart';
import '../../../core/utils/number_parse.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/save_bar.dart';
import '../application/customer_providers.dart';
import '../domain/customer.dart';
import '../domain/customer_input.dart';

/// Add a new customer, or edit [customer] when given.
class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.customer});

  final Customer? customer;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _nickname = TextEditingController(text: widget.customer?.nickname);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  bool _saving = false;

  bool get _isEdit => widget.customer != null;

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final input = CustomerInput(
      name: _name.text,
      nickname: _nickname.text,
      phone: toWesternDigits(_phone.text),
    );
    final repo = ref.read(customerRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final saved = _isEdit
          ? await repo.update(widget.customer!.id, input)
          : await repo.add(input);
      messenger.showSnackBar(
        SnackBar(content: Text('تم حفظ الزبون: ${saved.name}')),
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
      appBar: AppBar(title: Text(_isEdit ? 'تعديل الزبون' : 'زبون جديد')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            LabeledField(
              label: 'الاسم',
              child: TextFormField(
                controller: _name,
                autofocus: !_isEdit,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'مثال: أحمد سالم'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'اكتب اسم الزبون' : null,
              ),
            ),
            LabeledField(
              label: 'اللقب (اختياري)',
              child: TextFormField(
                controller: _nickname,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'للتمييز بين الأسماء المتشابهة، مثل: أبو محمد',
                ),
              ),
            ),
            LabeledField(
              label: 'رقم الجوال (اختياري)',
              child: TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(hintText: '059xxxxxxx'),
                validator: _validatePhone,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SaveBar(onPressed: _save, busy: _saving),
    );
  }

  static String? _validatePhone(String? value) {
    final v = toWesternDigits(value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (v.isEmpty) return null;
    if (!RegExp(r'^\+?\d{7,15}$').hasMatch(v)) return 'رقم الجوال غير صحيح';
    return null;
  }
}
