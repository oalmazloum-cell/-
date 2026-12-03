/// Editable fields of a customer, as entered in the form.
class CustomerInput {
  const CustomerInput({
    required this.name,
    this.nickname = '',
    this.phone = '',
  });

  final String name;
  final String nickname;
  final String phone;

  /// Trims all fields and collapses inner spaces.
  CustomerInput cleaned() => CustomerInput(
    name: _clean(name),
    nickname: _clean(nickname),
    phone: phone.replaceAll(RegExp(r'\s+'), ''),
  );

  static String _clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');
}
