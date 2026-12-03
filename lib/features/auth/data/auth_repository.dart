/// A sign-in failure with a message to show the user (Arabic).
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Sign-in for the shop owner (email + password).
abstract interface class AuthRepository {
  /// The signed-in user's id, or null; emits on every change.
  Stream<String?> watchUid();

  String? get currentUid;

  /// Throws [AuthFailure].
  Future<void> signIn({required String email, required String password});

  /// Creates the owner's account. Throws [AuthFailure].
  Future<void> signUp({required String email, required String password});
}
