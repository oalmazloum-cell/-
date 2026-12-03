import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/transactions/domain/quantity.dart';

void main() {
  group('whole units (حبة، وقية)', () {
    test('step by one', () {
      expect(stepUp(1, 'حبة'), 2);
      expect(stepDown(3, 'وقية'), 2);
    });
    test('below one removes the line', () {
      expect(stepDown(1, 'حبة'), isNull);
    });
  });

  group('fractional units (كيلو، لتر)', () {
    test('quarters below one kilo, halves above', () {
      expect(stepUp(0.25, 'كيلو'), 0.5);
      expect(stepUp(0.75, 'كيلو'), 1);
      expect(stepUp(1, 'كيلو'), 1.5);
      expect(stepUp(2, 'لتر'), 2.5);
    });
    test('stepping down mirrors stepping up', () {
      expect(stepDown(2, 'كيلو'), 1.5);
      expect(stepDown(1.5, 'كيلو'), 1);
      expect(stepDown(1, 'كيلو'), 0.75);
      expect(stepDown(0.5, 'كيلو'), 0.25);
    });
    test('at a quarter the line is removed', () {
      expect(stepDown(0.25, 'كيلو'), isNull);
    });
  });

  test('formats quantities with fraction glyphs', () {
    expect(formatQuantity(1), '1');
    expect(formatQuantity(0.5), '½');
    expect(formatQuantity(0.25), '¼');
    expect(formatQuantity(0.75), '¾');
    expect(formatQuantity(1.5), '1½');
    expect(formatQuantity(2.25), '2¼');
    expect(formatQuantity(0.3), '0.3');
  });

  test('describes a line', () {
    expect(describeLine(0.5, 'كيلو', 'خيار'), '½ كيلو خيار');
    expect(describeLine(2, 'حبة', 'دجاج'), '2 حبة دجاج');
  });
}
