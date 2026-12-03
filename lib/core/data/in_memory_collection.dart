import 'dart:async';

/// Simple observable in-memory collection keyed by id.
///
/// Temporary storage used until Firestore replaces it (phase 4).
class InMemoryCollection<T> {
  InMemoryCollection(this._idOf);

  final String Function(T) _idOf;
  final _items = <String, T>{};
  final _changes = StreamController<List<T>>.broadcast();

  List<T> get snapshot => List.unmodifiable(_items.values);

  T? get(String id) => _items[id];

  void put(T item) {
    _items[_idOf(item)] = item;
    _changes.add(snapshot);
  }

  /// Emits the current items immediately, then every change.
  Stream<List<T>> watch() => Stream.multi((controller) {
    controller.add(snapshot);
    final sub = _changes.stream.listen(controller.add);
    controller.onCancel = sub.cancel;
  });

  Future<void> dispose() => _changes.close();
}
