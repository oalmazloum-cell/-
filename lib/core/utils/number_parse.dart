/// Converts Arabic-Indic (٠-٩) and Persian (۰-۹) digits to Western digits,
/// and the Arabic decimal separator (٫) and comma (،) to a dot.
String toWesternDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
    } else if (rune == 0x066B || rune == 0x060C) {
      buffer.write('.');
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// Parses a user-typed amount that may use Arabic digits. Null if invalid.
double? parseAmount(String input) =>
    double.tryParse(toWesternDigits(input.trim()));
