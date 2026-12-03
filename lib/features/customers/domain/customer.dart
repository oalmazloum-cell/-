/// A shop customer who buys on credit.
class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.nickname,
    required this.phone,
    required this.publicToken,
    required this.balance,
    required this.totalPurchases,
    required this.totalPaid,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;

  /// Extra label to tell apart customers with similar names.
  final String nickname;
  final String phone;

  /// Long random token used in the customer's public link.
  final String publicToken;

  /// Remaining amount owed (purchases − paid).
  final double balance;
  final double totalPurchases;
  final double totalPaid;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Name with nickname, e.g. `أحمد سالم (أبو محمد)`.
  String get displayName => nickname.isEmpty ? name : '$name ($nickname)';

  Customer copyWith({
    String? name,
    String? nickname,
    String? phone,
    String? publicToken,
    double? balance,
    double? totalPurchases,
    double? totalPaid,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      phone: phone ?? this.phone,
      publicToken: publicToken ?? this.publicToken,
      balance: balance ?? this.balance,
      totalPurchases: totalPurchases ?? this.totalPurchases,
      totalPaid: totalPaid ?? this.totalPaid,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
