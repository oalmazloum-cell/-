import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/utils/token_generator.dart';

void main() {
  test('public tokens are long, alphanumeric and unique', () {
    expect(publicTokenLength, greaterThanOrEqualTo(32));
    final tokens = List.generate(500, (_) => generateToken(publicTokenLength));
    for (final t in tokens) {
      expect(t.length, publicTokenLength);
      expect(RegExp(r'^[A-Za-z0-9]+$').hasMatch(t), isTrue);
    }
    expect(tokens.toSet().length, tokens.length);
  });
}
