import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/errors/validation_exception.dart';
import 'package:hisabi/core/utils/token_generator.dart';
import 'package:hisabi/features/customers/data/in_memory_customer_repository.dart';
import 'package:hisabi/features/customers/domain/customer_input.dart';

void main() {
  late DateTime now;
  late InMemoryCustomerRepository repo;

  setUp(() {
    now = DateTime(2026, 12, 3, 10);
    repo = InMemoryCustomerRepository(clock: () => now);
  });

  test(
    'add creates a customer with zero balances and a public token',
    () async {
      final c = await repo.add(
        const CustomerInput(
          name: '  أحمد   سالم ',
          nickname: ' أبو محمد ',
          phone: '059 912 3456',
        ),
      );
      expect(c.name, 'أحمد سالم');
      expect(c.nickname, 'أبو محمد');
      expect(c.phone, '0599123456');
      expect(c.balance, 0);
      expect(c.totalPurchases, 0);
      expect(c.totalPaid, 0);
      expect(c.publicToken.length, greaterThanOrEqualTo(32));
      expect(c.publicToken.length, publicTokenLength);
      expect(c.createdAt, now);
      expect(await repo.getById(c.id), isNotNull);
    },
  );

  test('each customer gets a different token and id', () async {
    final a = await repo.add(const CustomerInput(name: 'أ'));
    final b = await repo.add(const CustomerInput(name: 'ب'));
    expect(a.id, isNot(b.id));
    expect(a.publicToken, isNot(b.publicToken));
  });

  test('rejects an empty name', () {
    expect(
      () => repo.add(const CustomerInput(name: '   ')),
      throwsA(isA<ValidationException>()),
    );
  });

  test(
    'update changes editable fields and keeps token and createdAt',
    () async {
      final c = await repo.add(const CustomerInput(name: 'خالد'));
      now = DateTime(2026, 12, 4);
      final u = await repo.update(
        c.id,
        const CustomerInput(name: 'خالد حمدان', nickname: 'أبو علي'),
      );
      expect(u.name, 'خالد حمدان');
      expect(u.nickname, 'أبو علي');
      expect(u.publicToken, c.publicToken);
      expect(u.createdAt, c.createdAt);
      expect(u.updatedAt, DateTime(2026, 12, 4));
    },
  );

  test('watchAll emits the current list then every change', () async {
    await repo.add(const CustomerInput(name: 'أول'));
    final emissions = <int>[];
    final sub = repo.watchAll().listen((l) => emissions.add(l.length));
    await Future<void>.delayed(Duration.zero);
    await repo.add(const CustomerInput(name: 'ثاني'));
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(emissions, [1, 2]);
  });
}
