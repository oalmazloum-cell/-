import 'dart:async';

import 'package:hisabi/features/auth/data/auth_repository.dart';

/// In-memory [AuthRepository] for widget tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({String? signedInUid, this.password = 'secret123'})
    : _uid = signedInUid;

  /// The only password accepted by [signIn].
  final String password;
  final _accounts = <String>{'owner@shop.ps'};
  String? _uid;
  final _changes = StreamController<String?>.broadcast();

  @override
  String? get currentUid => _uid;

  @override
  Stream<String?> watchUid() => Stream.multi((c) {
    c.add(_uid);
    final sub = _changes.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (!_accounts.contains(email.trim()) || password != this.password) {
      throw const AuthFailure('البريد أو كلمة السر غير صحيحة');
    }
    _set('uid-${email.trim()}');
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    if (!_accounts.add(email.trim())) {
      throw const AuthFailure('يوجد حساب بهذا البريد');
    }
    _set('uid-${email.trim()}');
  }

  void _set(String? uid) {
    _uid = uid;
    _changes.add(uid);
  }
}
