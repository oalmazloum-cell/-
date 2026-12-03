import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/validation_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/save_bar.dart';
import '../../customers/application/customer_providers.dart';
import '../../transactions/application/transaction_providers.dart';
import '../../transactions/presentation/widgets/amount_field.dart';
import '../../transactions/presentation/widgets/customer_selector.dart';

/// Records a payment from a customer.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, this.initialCustomerId});

  final String? initialCustomerId;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  late String? _customerId = widget.initialCustomerId;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (_customerId == null) {
      messenger.showSnackBar(const SnackBar(content: Text('اختر الزبون')));
      return;
    }
    final amount = AmountField.valueOf(_amount);
    if (amount == null || amount <= 0) {
      messenger.showSnackBar(const SnackBar(content: Text('اكتب مبلغ الدفعة')));
      return;
    }
    setState(() => _saving = true);
    try {
      final tx = await ref
          .read(ledgerServiceProvider)
          .addPayment(
            customerId: _customerId!,
            amount: amount,
            note: _note.text,
          );
      final name =
          ref.read(customerByIdProvider(_customerId!)).value?.name ?? '';
      messenger.showSnackBar(
        SnackBar(
          content: Text('تم تسجيل دفعة ${formatMoney(tx.amount)} من $name'),
        ),
      );
      navigator.pop(tx);
    } on ValidationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customer = _customerId == null
        ? null
        : ref.watch(customerByIdProvider(_customerId!)).value;
    final amount = AmountField.valueOf(_amount);
    final overpay =
        customer != null && amount != null && amount > customer.balance;

    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل دفعة')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          LabeledField(
            label: 'الزبون',
            child: CustomerSelector(
              customer: customer,
              accent: AppColors.blue,
              onChanged: (c) => setState(() => _customerId = c.id),
            ),
          ),
          LabeledField(
            label: 'المبلغ المدفوع',
            child: AmountField(
              controller: _amount,
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (overpay)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(
                'المبلغ أكبر من المتبقي (${formatMoney(customer.balance)})، '
                'وسيصبح الفرق رصيداً للزبون.',
                style: const TextStyle(
                  color: AppColors.yellow,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          LabeledField(
            label: 'ملاحظة (اختياري)',
            child: TextField(controller: _note),
          ),
        ],
      ),
      bottomNavigationBar: SaveBar(
        label: 'حفظ الدفعة',
        color: AppColors.blue,
        busy: _saving,
        onPressed: _save,
      ),
    );
  }
}
