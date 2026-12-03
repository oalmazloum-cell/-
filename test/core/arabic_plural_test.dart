import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/utils/arabic_plural.dart';

void main() {
  test('indebted customers label agrees with the number', () {
    expect(indebtedCustomersLabel(0), 'لا توجد ديون');
    expect(indebtedCustomersLabel(1), 'على زبون واحد');
    expect(indebtedCustomersLabel(2), 'على زبونين');
    expect(indebtedCustomersLabel(5), 'على 5 زبائن');
    expect(indebtedCustomersLabel(23), 'على 23 زبوناً');
  });
}
