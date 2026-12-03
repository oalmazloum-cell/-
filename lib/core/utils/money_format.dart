/// Formats an amount in shekels, e.g. `1,250 ₪` or `12.5 ₪`.
String formatMoney(num amount) {
  final isNegative = amount < 0;
  final abs = amount.abs();
  final hasFraction = abs != abs.roundToDouble();
  final whole = abs.truncate().toString();
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final fraction = hasFraction
      ? '.${abs.toStringAsFixed(2).split('.').last.replaceFirst(RegExp(r'0$'), '')}'
      : '';
  return '${isNegative ? '-' : ''}$grouped$fraction ₪';
}
