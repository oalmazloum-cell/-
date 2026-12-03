import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/validation_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/save_bar.dart';
import '../../customers/application/customer_providers.dart';
import '../../items/presentation/item_picker_sheet.dart';
import '../../transactions/application/transaction_providers.dart';
import '../../transactions/domain/debt_draft.dart';
import '../../transactions/presentation/widgets/amount_field.dart';
import '../../transactions/presentation/widgets/customer_selector.dart';
import '../../transactions/presentation/widgets/draft_line_tile.dart';
import '../../transactions/presentation/widgets/total_banner.dart';

/// Records a new debt: customer, items with quantities, or a manual amount.
class NewDebtScreen extends ConsumerStatefulWidget {
  const NewDebtScreen({super.key, this.initialCustomerId});

  final String? initialCustomerId;

  @override
  ConsumerState<NewDebtScreen> createState() => _NewDebtScreenState();
}

class _NewDebtScreenState extends ConsumerState<NewDebtScreen> {
  late String? _customerId = widget.initialCustomerId;
  DebtDraft _draft = const DebtDraft();
  final _manual = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _manual.dispose();
    _note.dispose();
    super.dispose();
  }

  double? get _manualAmount => AmountField.valueOf(_manual);

  Future<void> _addItem() async {
    final item = await pickItem(context);
    if (item != null) setState(() => _draft = _draft.addItem(item));
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (_customerId == null) {
      messenger.showSnackBar(const SnackBar(content: Text('اختر الزبون')));
      return;
    }
    if (_manual.text.trim().isNotEmpty && _manualAmount == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('اكتب المبلغ بشكل صحيح')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final tx = await ref
          .read(ledgerServiceProvider)
          .addDebt(
            customerId: _customerId!,
            lines: [for (final l in _draft.lines) l.toTxLine()],
            amount: _manualAmount,
            note: _note.text,
          );
      final name =
          ref.read(customerByIdProvider(_customerId!)).value?.name ?? '';
      messenger.showSnackBar(
        SnackBar(
          content: Text('تم تسجيل دين ${formatMoney(tx.amount)} على $name'),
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
    final manual = _manualAmount;
    final total = _draft.amount(manual);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('دين جديد')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          LabeledField(
            label: 'الزبون',
            child: CustomerSelector(
              customer: customer,
              accent: AppColors.red,
              onChanged: (c) => setState(() => _customerId = c.id),
            ),
          ),
          Row(
            children: [
              Expanded(child: Text('الأصناف', style: textTheme.titleMedium)),
              TextButton.icon(
                onPressed: _addItem,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.yellow,
                  minimumSize: const Size(kMinTapSize, kMinTapSize),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة صنف'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (_draft.lines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'لم تختر أصنافاً. أضف أصنافاً أو اكتب المبلغ مباشرة.',
                style: textTheme.bodySmall,
              ),
            ),
          for (var i = 0; i < _draft.lines.length; i++) ...[
            DraftLineTile(
              line: _draft.lines[i],
              onIncrement: () => setState(() => _draft = _draft.increment(i)),
              onDecrement: () => setState(() => _draft = _draft.decrement(i)),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          LabeledField(
            label: _draft.lines.isEmpty
                ? 'المبلغ'
                : 'المبلغ (اتركه فارغاً لاستخدام مجموع الأصناف)',
            child: AmountField(
              controller: _manual,
              hint: _draft.lines.isEmpty
                  ? '0'
                  : _draft.itemsTotal.toString().replaceFirst(
                      RegExp(r'\.0$'),
                      '',
                    ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          LabeledField(
            label: 'ملاحظة (اختياري)',
            child: TextField(
              controller: _note,
              decoration: const InputDecoration(hintText: 'مثال: خبز وحليب'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            child: TotalBanner(
              label: 'مجموع الدين',
              caption: manual != null
                  ? 'مبلغ مكتوب يدوياً'
                  : _draft.lines.isEmpty
                  ? null
                  : 'محسوب من الأصناف',
              amount: total,
              color: AppColors.red,
            ),
          ),
          SaveBar(
            label: 'حفظ الدين',
            color: AppColors.red,
            busy: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
