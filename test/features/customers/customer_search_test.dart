import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/customers/application/customer_search.dart';
import 'package:hisabi/features/customers/domain/customer.dart';

Customer _c(
  String name, {
  String nickname = '',
  String phone = '',
  int day = 1,
}) => Customer(
  id: name + nickname,
  name: name,
  nickname: nickname,
  phone: phone,
  publicToken: 't',
  balance: 0,
  totalPurchases: 0,
  totalPaid: 0,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026, 1, day),
);

void main() {
  final list = [
    _c('أحمد سالم', nickname: 'أبو محمد', phone: '0599123456'),
    _c('أحمد سالم', nickname: 'الحلاق'),
    _c('مصطفى عيسى'),
    _c('فاطمة'),
  ];

  test('empty query returns all', () {
    expect(searchCustomers(list, '  '), list);
  });

  test('matches without hamza', () {
    expect(searchCustomers(list, 'احمد').length, 2);
  });

  test('matches nickname written differently', () {
    final r = searchCustomers(list, 'ابو محمد');
    expect(r.single.nickname, 'أبو محمد');
  });

  test('all words must match (name + nickname)', () {
    final r = searchCustomers(list, 'احمد الحلاق');
    expect(r.single.nickname, 'الحلاق');
  });

  test('matches ى/ي and ة/ه', () {
    expect(searchCustomers(list, 'مصطفي عيسي').length, 1);
    expect(searchCustomers(list, 'فاطمه').length, 1);
  });

  test('matches phone digits', () {
    expect(searchCustomers(list, '0599').length, 1);
  });

  test('sortByRecent puts the latest update first', () {
    final sorted = sortByRecent([
      _c('a', day: 1),
      _c('b', day: 5),
      _c('c', day: 3),
    ]);
    expect(sorted.map((c) => c.name), ['b', 'c', 'a']);
  });
}
