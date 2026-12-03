import 'package:cloud_firestore/cloud_firestore.dart';

/// All Firestore locations used by the app.
///
/// The shop's id is its owner's uid, so each owner has exactly one shop.
class FirestorePaths {
  const FirestorePaths(this.db, this.shopId);

  final FirebaseFirestore db;
  final String shopId;

  DocumentReference<Map<String, dynamic>> get shop =>
      db.collection('shops').doc(shopId);

  CollectionReference<Map<String, dynamic>> get customers =>
      shop.collection('customers');

  CollectionReference<Map<String, dynamic>> get items =>
      shop.collection('items');

  CollectionReference<Map<String, dynamic>> get transactions =>
      shop.collection('transactions');

  DocumentReference<Map<String, dynamic>> publicLedger(String token) =>
      db.collection('publicLedgers').doc(token);
}
