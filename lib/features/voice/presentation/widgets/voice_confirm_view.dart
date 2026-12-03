import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../items/presentation/item_picker_sheet.dart';
import '../../../transactions/domain/ledger_transaction.dart';
import '../../../transactions/presentation/widgets/amount_field.dart';
import '../../../transactions/presentation/widgets/customer_selector.dart';
import '../../../transactions/presentation/widgets/draft_line_tile.dart';
import '../../application/voice_providers.dart';
import '../../application/voice_state.dart';
import '../../domain/voice_draft.dart';
import 'customer_candidates.dart';
import 'voice_type_toggle.dart';
import 'voice_summary_tiles.dart';

/// "هذا ما فهمته": the understood command, read-only or editable.
class VoiceConfirmView extends ConsumerStatefulWidget {
  const VoiceConfirmView({
    super.key,
    required this.state,
    this.lockMode = false,
  });

  final VoiceState state;

  /// Record-only mode: the customer list is not shown.
  final bool lockMode;

  @override
  ConsumerState<VoiceConfirmView> createState() => _VoiceConfirmViewState();
}

class _VoiceConfirmViewState extends ConsumerState<VoiceConfirmView> {
  late final _amount = TextEditingController(
    text: _amountText(widget.state.draft!.amount),
  );

  static String _amountText(double? v) =>
      v == null ? '' : v.toString().replaceFirst(RegExp(r'\.0$'), '');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(voiceControllerProvider.notifier);
    final state = widget.state;
    final draft = state.draft!;
    final editing = state.editing;
    final textTheme = Theme.of(context).textTheme;
    final type = draft.type;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('هذا ما فهمته', style: textTheme.headlineMedium),
        const SizedBox(height: 14),
        if (state.awaitingAnswer)
          const VoiceNote(
            text: 'أستمع… قل "نعم" للحفظ أو "لا" للإلغاء',
            color: AppColors.orange,
          ),
        if (state.message != null)
          VoiceNote(text: state.message!, color: AppColors.red),
        // Type.
        if (editing || type == null)
          LabeledField(
            label: 'نوع العملية',
            child: VoiceTypeToggle(type: type, onChanged: controller.setType),
          )
        else ...[
          SummaryBox(
            label: 'نوع العملية',
            child: TypeChip(type: type),
          ),
          const SizedBox(height: 10),
        ],
        // Customer.
        if (draft.candidates.isNotEmpty) ...[
          CustomerCandidates(
            candidates: draft.candidates,
            onSelected: controller.setCustomer,
          ),
          const SizedBox(height: 10),
        ] else if (draft.customer == null && widget.lockMode)
          const VoiceNote(
            text:
                'لم أعرف الزبون. أعد التسجيل وقل اسمه بوضوح، '
                'أو افتح التطبيق لتسجيلها.',
          )
        else if (editing || draft.customer == null)
          LabeledField(
            label: 'الزبون',
            child: CustomerSelector(
              customer: draft.customer,
              accent: AppColors.yellow,
              onChanged: controller.setCustomer,
            ),
          )
        else ...[
          SummaryBox(
            label: 'الزبون',
            child: Text(
              draft.customer!.displayName,
              style: textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 10),
        ],
        // Items (debts only).
        if (type != TxType.payment) ..._items(context, draft, editing),
        // Amount.
        if (editing)
          LabeledField(
            label: draft.lines.isEmpty
                ? 'المبلغ'
                : 'المبلغ (اتركه فارغاً لاستخدام مجموع الأصناف)',
            child: AmountField(
              controller: _amount,
              hint: _amountText(draft.items.itemsTotal),
              onChanged: (_) =>
                  controller.setAmount(AmountField.valueOf(_amount)),
            ),
          )
        else
          _AmountBox(draft: draft),
        const SizedBox(height: 12),
        for (final m in draft.missing)
          if (!(widget.lockMode && m == 'الزبون')) VoiceNote(text: 'ناقص: $m'),
        if (draft.hasUnpricedLines && !draft.isAmountStated)
          const VoiceNote(
            text: 'بعض الأصناف قيلت بوحدة غير وحدة بيعها، اكتب المبلغ.',
          ),
        if (draft.unknownWords.isNotEmpty)
          VoiceNote(
            text: 'كلمات لم أفهمها: ${draft.unknownWords.join('، ')}',
            color: AppColors.textSecondary,
          ),
        const SizedBox(height: 4),
        Text('سمعت: «${draft.transcript}»', style: textTheme.bodySmall),
      ],
    );
  }

  List<Widget> _items(BuildContext context, VoiceDraft draft, bool editing) {
    final controller = ref.read(voiceControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    if (!editing) {
      if (draft.lines.isEmpty) return const [];
      return [
        SummaryBox(
          label: 'الأصناف',
          child: Column(
            children: [for (final l in draft.lines) SummaryLine(line: l)],
          ),
        ),
        const SizedBox(height: 10),
      ];
    }
    return [
      Row(
        children: [
          Expanded(child: Text('الأصناف', style: textTheme.titleMedium)),
          TextButton.icon(
            onPressed: () async {
              final item = await pickItem(context);
              if (item != null) controller.addItem(item);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.yellow,
              minimumSize: const Size(kMinTapSize, kMinTapSize),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة صنف'),
          ),
        ],
      ),
      for (var i = 0; i < draft.lines.length; i++) ...[
        DraftLineTile(
          line: draft.lines[i],
          onIncrement: () => controller.increment(i),
          onDecrement: () => controller.decrement(i),
        ),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 6),
    ];
  }
}

class _AmountBox extends StatelessWidget {
  const _AmountBox({required this.draft});

  final VoiceDraft draft;

  @override
  Widget build(BuildContext context) {
    final color = draft.type == TxType.payment
        ? AppColors.green
        : AppColors.red;
    return SummaryBox(
      label: draft.isAmountStated
          ? 'المبلغ (كما قلته)'
          : 'المبلغ (محسوب من الأصناف)',
      child: Text(
        formatMoney(draft.total),
        style: Theme.of(context).textTheme.displayMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w900),
      ),
    );
  }
}
