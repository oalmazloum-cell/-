import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config/app_config.dart';
import '../../transactions/data/transaction_mapper.dart';
import '../../transactions/domain/ledger_transaction.dart';

/// How many transactions the customer's public page keeps.
const publicLedgerMaxTransactions = 200;

/// The read-only copy at `publicLedgers/{publicToken}` that the customer's
/// web page reads. It holds only what the customer may see.
///
/// `transactions` is a map keyed by transaction id so single entries can be
/// added or removed offline without reading the document first.
Map<String, Object?> newPublicLedger({
  required String ownerUid,
  required String customerName,
  required DateTime now,
}) => {
  'ownerUid': ownerUid,
  'shopName': AppConfig.shopName,
  'customerName': customerName,
  'balance': 0,
  'totalPurchases': 0,
  'totalPaid': 0,
  'transactions': <String, Object?>{},
  'updatedAt': Timestamp.fromDate(now),
};

/// What the customer sees of one transaction.
Map<String, Object?> publicEntry(LedgerTransaction tx) => {
  'type': tx.type.name,
  'amount': tx.amount,
  'lines': [for (final l in tx.lines) lineToMap(l)],
  'note': tx.note,
  'createdAt': Timestamp.fromDate(tx.createdAt),
};

/// Field increments for a transaction ([sign] = -1 to reverse it).
Map<String, Object> totalsDelta(LedgerTransaction tx, {int sign = 1}) {
  final a = tx.amount * sign;
  return tx.isDebt
      ? {
          'totalPurchases': FieldValue.increment(a),
          'balance': FieldValue.increment(a),
        }
      : {
          'totalPaid': FieldValue.increment(a),
          'balance': FieldValue.increment(-a),
        };
}
