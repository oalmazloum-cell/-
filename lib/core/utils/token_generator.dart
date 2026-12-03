import 'dart:math';

const _alphabet =
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

final _random = Random.secure();

/// Cryptographically secure random token made of letters and digits.
String generateToken([int length = 40]) => String.fromCharCodes(
  List.generate(
    length,
    (_) => _alphabet.codeUnitAt(_random.nextInt(_alphabet.length)),
  ),
);

/// Length of the customer's public link token (at least 32 per spec).
const publicTokenLength = 40;

/// Random document id.
String generateId() => generateToken(20);
