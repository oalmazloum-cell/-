import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_helpers.dart';
import '../../transactions/domain/ledger_transaction.dart';
import '../domain/customer.dart';

Customer customerFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final d = doc.data() ?? const {};
  return Customer(
    id: doc.id,
    name: d['name'] as String? ?? '',
    nickname: d['nickname'] as String? ?? '',
    phone: d['phone'] as String? ?? '',
    publicToken: d['publicToken'] as String? ?? '',
    // Rounded because totals are updated with increments.
    balance: roundMoney(readDouble(d['balance'])),
    totalPurchases: roundMoney(readDouble(d['totalPurchases'])),
    totalPaid: roundMoney(readDouble(d['totalPaid'])),
    createdAt: readDate(d['createdAt']),
    updatedAt: readDate(d['updatedAt']),
  );
}

Map<String, Object?> customerToMap(Customer c) => {
  'name': c.name,
  'nickname': c.nickname,
  'phone': c.phone,
  'publicToken': c.publicToken,
  'balance': c.balance,
  'totalPurchases': c.totalPurchases,
  'totalPaid': c.totalPaid,
  'createdAt': Timestamp.fromDate(c.createdAt),
  'updatedAt': Timestamp.fromDate(c.updatedAt),
};
