import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';
import 'package:hisabi/features/voice/domain/confirmation_speech.dart';

void main() {
  test('جملة تأكيد دين بالأصناف', () {
    final text = buildConfirmationSpeech(
      type: TxType.debt,
      customerName: 'أحمد سالم',
      amount: 50,
      lines: const [
        (quantity: 1, unit: 'وقية', itemName: 'كفتة'),
        (quantity: 0.5, unit: 'كيلو', itemName: 'خيار'),
      ],
    );
    expect(
      text,
      'دين على أحمد سالم: وقية كفتة، نص كيلو خيار. المبلغ 50 شيكل. '
      'أحفظ؟ قل نعم أو لا',
    );
  });

  test('جملة تأكيد دفعة', () {
    expect(
      buildConfirmationSpeech(
        type: TxType.payment,
        customerName: 'سمير',
        amount: 20.5,
      ),
      'دفعة من سمير. المبلغ 20.5 شيكل. أحفظ؟ قل نعم أو لا',
    );
  });

  test('الكميات كما تُقال', () {
    expect(spokenQuantity(1, 'كيلو'), 'كيلو');
    expect(spokenQuantity(1.5, 'كيلو'), 'كيلو ونص');
    expect(spokenQuantity(2.5, 'كيلو'), '2 كيلو ونص');
    expect(spokenQuantity(0.25, 'كيلو'), 'ربع كيلو');
    expect(spokenQuantity(3, 'حبة'), '3 حبة');
  });
}
