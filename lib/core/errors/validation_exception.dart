/// Raised when user input can't be saved; [message] is shown to the user.
class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}
