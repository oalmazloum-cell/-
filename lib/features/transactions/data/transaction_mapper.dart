import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_helpers.dart';
import '../domain/ledger_transaction.dart';

Map<String, Object?> lineToMap(TxLine l) => {
  'itemName': l.itemName,
  'quantity': l.quantity,
  'unit': l.unit,
  'price': l.price,
};

TxLine lineFromMap(Map<String, dynamic> m) => TxLine(
  itemName: m['itemName'] as String? ?? '',
  quantity: readDouble(m['quantity']),
  unit: m['unit'] as String? ?? '',
  price: readDouble(m['price']),
);

Map<String, Object?> transactionToMap(LedgerTransaction tx) => {
  'customerId': tx.customerId,
  'type': tx.type.name,
  'lines': [for (final l in tx.lines) lineToMap(l)],
  'amount': tx.amount,
  'note': tx.note,
  'source': tx.source.name,
  'createdAt': Timestamp.fromDate(tx.createdAt),
  'deleted': tx.deleted,
  'deletedAt': tx.deletedAt == null ? null : Timestamp.fromDate(tx.deletedAt!),
};

LedgerTransaction transactionFromDoc(
  DocumentSnapshot<Map<String, dynamic>> doc,
) {
  final d = doc.data() ?? const {};
  return LedgerTransaction(
    id: doc.id,
    customerId: d['customerId'] as String? ?? '',
    type: d['type'] == TxType.payment.name ? TxType.payment : TxType.debt,
    lines: [
      for (final l in (d['lines'] as List?) ?? const [])
        lineFromMap(Map<String, dynamic>.from(l as Map)),
    ],
    amount: readDouble(d['amount']),
    note: d['note'] as String? ?? '',
    source: d['source'] == TxSource.voice.name
        ? TxSource.voice
        : TxSource.manual,
    createdAt: readDate(d['createdAt']),
    deleted: d['deleted'] as bool? ?? false,
    deletedAt: d['deletedAt'] == null ? null : readDate(d['deletedAt']),
  );
}
