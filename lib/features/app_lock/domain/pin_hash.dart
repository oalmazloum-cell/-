import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Number of digits of the app PIN.
const pinLength = 4;

/// Hashes [pin] with [salt] (repeated SHA-256 so it is not stored readable).
String hashPin(String pin, String salt) {
  List<int> bytes = utf8.encode('$salt:$pin');
  for (var i = 0; i < 20000; i++) {
    bytes = sha256.convert(bytes).bytes;
  }
  return base64Encode(bytes);
}

bool isValidPin(String pin) =>
    pin.length == pinLength && RegExp(r'^\d+$').hasMatch(pin);
