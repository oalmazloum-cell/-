/// The owner's shop document.
abstract interface class ShopRepository {
  /// Creates the shop document if missing (owner = signed-in user).
  Future<void> ensureShop();
}
