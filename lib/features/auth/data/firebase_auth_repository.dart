import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';

/// [AuthRepository] backed by Firebase Auth. The session is kept on the
/// device, so the app opens without internet after the first sign-in.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<String?> watchUid() => _auth.authStateChanges().map((u) => u?.uid);

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () => _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
      );

  @override
  Future<void> signUp({required String email, required String password}) =>
      _guard(
        () => _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
      );

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(authErrorMessage(e.code));
    }
  }
}

/// Arabic message for a Firebase Auth error code.
String authErrorMessage(String code) => switch (code) {
  'invalid-email' => 'البريد الإلكتروني غير صحيح',
  'user-not-found' ||
  'wrong-password' ||
  'invalid-credential' => 'البريد أو كلمة السر غير صحيحة',
  'user-disabled' => 'هذا الحساب موقوف',
  'email-already-in-use' => 'يوجد حساب بهذا البريد، اضغط "دخول" بدلاً من ذلك',
  'weak-password' => 'كلمة السر ضعيفة، استخدم 6 أحرف على الأقل',
  'network-request-failed' =>
    'لا يوجد إنترنت. أول تسجيل دخول يحتاج إنترنت، وبعدها يعمل التطبيق بدونه',
  'too-many-requests' => 'محاولات كثيرة، انتظر قليلاً ثم حاول مرة أخرى',
  _ => 'تعذّر تسجيل الدخول ($code)',
};
