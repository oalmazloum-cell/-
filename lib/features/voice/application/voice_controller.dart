import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/validation_exception.dart';
import '../../../core/utils/money_format.dart';
import '../../customers/application/customer_providers.dart';
import '../../customers/domain/customer.dart';
import '../../items/application/item_providers.dart';
import '../../items/domain/shop_item.dart';
import '../../transactions/application/transaction_providers.dart';
import '../../transactions/domain/ledger_transaction.dart';
import '../data/speech_service.dart';
import '../domain/confirmation_speech.dart';
import '../domain/voice_draft.dart';
import '../domain/voice_parser.dart';
import '../domain/yes_no.dart';
import 'voice_providers.dart';
import 'voice_state.dart';

/// Drives a voice command: record → understand → confirm (on screen and
/// by voice) → save. Nothing is saved without an explicit "حفظ" / "نعم".
class VoiceController extends Notifier<VoiceState> {
  /// Bumped on every new step; async work from an older step is ignored.
  int _session = 0;

  late SpeechService _speech;
  late TtsService _tts;

  @override
  VoiceState build() {
    // Keep customers and items loaded (Riverpod pauses unlistened
    // providers) without rebuilding this controller when they change.
    ref
      ..listen(customersProvider, (_, _) {})
      ..listen(itemsProvider, (_, _) {});
    final speech = _speech = ref.read(speechServiceProvider);
    final tts = _tts = ref.read(ttsServiceProvider);
    ref.onDispose(() {
      _session++;
      speech.cancel();
      tts.stop();
    });
    return const VoiceState(stage: VoiceStage.listening);
  }

  bool _isCurrent(int session) => ref.mounted && session == _session;

  /// Starts (or restarts) recording a command.
  Future<void> start() async {
    final session = ++_session;
    await _tts.stop();
    state = const VoiceState(stage: VoiceStage.listening);
    String text;
    try {
      text = await _speech.listen(
        onPartial: (words) {
          if (_isCurrent(session)) state = state.copyWith(partialText: words);
        },
      );
    } on SpeechUnavailable catch (e) {
      if (_isCurrent(session)) _fail(e.message);
      return;
    }
    if (!_isCurrent(session)) return;
    if (text.trim().isEmpty) {
      _fail('لم أسمع شيئاً. اضغط "إعادة التسجيل" وتكلّم بوضوح.');
      return;
    }
    final customers = await ref.read(customersProvider.future);
    final items = await ref.read(itemsProvider.future);
    if (!_isCurrent(session)) return;
    final result = VoiceParser(customers: customers, items: items).parse(text);
    state = VoiceState(
      stage: VoiceStage.confirming,
      partialText: text,
      draft: VoiceDraft.fromResult(result),
    );
    await _confirmByVoice(session);
  }

  void _fail(String message) =>
      state = VoiceState(stage: VoiceStage.failed, message: message);

  /// Reads the summary aloud, then listens for "نعم" / "لا".
  Future<void> _confirmByVoice(int session) async {
    final draft = state.draft!;
    if (!draft.isComplete) {
      await _tts.speak('${_missingSpeech(draft)} أكمل من الشاشة.');
      return;
    }
    await _tts.speak(
      buildConfirmationSpeech(
        type: draft.type!,
        customerName: draft.customer!.name,
        amount: draft.total,
        lines: [
          for (final l in draft.lines)
            (quantity: l.quantity, unit: l.unit, itemName: l.itemName),
        ],
      ),
    );
    if (!_isCurrent(session) || state.editing) return;
    state = state.copyWith(awaitingAnswer: true);
    String answer;
    try {
      answer = await _speech.listen(
        listenFor: const Duration(seconds: 8),
        pauseFor: const Duration(seconds: 2),
      );
    } on SpeechUnavailable {
      answer = '';
    }
    if (!_isCurrent(session)) return;
    state = state.copyWith(awaitingAnswer: false);
    switch (parseYesNo(answer)) {
      case YesNo.yes:
        await save();
      case YesNo.no:
        await cancel();
      case null:
        break; // Wait for a tap.
    }
  }

  String _missingSpeech(VoiceDraft d) {
    if (d.candidates.isNotEmpty) {
      return 'في أكتر من زبون بهذا الاسم، اختر الزبون.';
    }
    if (d.customer == null) return 'لم أعرف الزبون.';
    if (d.type == null) return 'هل هي دين أم دفعة؟';
    return 'لم أعرف المبلغ.';
  }

  /// Saves the confirmed draft as a voice transaction.
  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || !draft.isComplete) return;
    if (state.stage == VoiceStage.saving || state.stage == VoiceStage.saved) {
      return;
    }
    final session = ++_session;
    await _speech.cancel();
    await _tts.stop();
    state = state.copyWith(stage: VoiceStage.saving, awaitingAnswer: false);
    final ledger = ref.read(ledgerServiceProvider);
    try {
      final tx = draft.type == TxType.debt
          ? await ledger.addDebt(
              customerId: draft.customer!.id,
              lines: [for (final l in draft.lines) l.toTxLine()],
              amount: draft.amount,
              source: TxSource.voice,
            )
          : await ledger.addPayment(
              customerId: draft.customer!.id,
              amount: draft.total,
              source: TxSource.voice,
            );
      if (!ref.mounted) return;
      state = state.copyWith(
        stage: VoiceStage.saved,
        message: savedMessage(draft.customer!.name, tx.amount),
      );
      if (_isCurrent(session)) await _tts.speak('تم الحفظ');
    } on ValidationException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(stage: VoiceStage.confirming, message: e.message);
    }
  }

  /// Cancels: nothing is saved.
  Future<void> cancel() async {
    _session++;
    await _speech.cancel();
    await _tts.stop();
    if (!ref.mounted) return;
    state = state.copyWith(stage: VoiceStage.cancelled, awaitingAnswer: false);
  }

  /// Switches to manual editing and stops the voice confirmation.
  Future<void> edit() async {
    _session++;
    state = state.copyWith(editing: true, awaitingAnswer: false);
    await _speech.cancel();
    await _tts.stop();
  }

  // ---- edits (manual) ----

  void _update(VoiceDraft Function(VoiceDraft d) change) {
    final d = state.draft;
    if (d != null) state = state.copyWith(draft: change(d));
  }

  void setType(TxType type) => _update((d) => d.copyWith(type: type));

  void setCustomer(Customer c) => _update((d) => d.copyWith(customer: c));

  void addItem(ShopItem item) => _update((d) => d.addItem(item));

  void increment(int i) =>
      _update((d) => d.copyWith(items: d.items.increment(i)));

  void decrement(int i) =>
      _update((d) => d.copyWith(items: d.items.decrement(i)));

  /// Typed amount; null goes back to the items total.
  void setAmount(double? amount) =>
      _update((d) => d.copyWith(amount: () => amount));
}

/// e.g. "تم الحفظ: أحمد · 50 ₪".
String savedMessage(String customerName, double amount) =>
    'تم الحفظ: $customerName · ${formatMoney(amount)}';
