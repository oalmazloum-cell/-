import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Commits [batch] without waiting for the server.
///
/// With offline persistence the change is applied to the local cache at
/// once (screens update immediately) and synced when the internet is back.
/// Awaiting the commit would block forever while offline.
void commitInBackground(WriteBatch batch) {
  unawaited(
    batch.commit().catchError((Object e) {
      debugPrint('Firestore write failed: $e');
    }),
  );
}

/// Reads a document from the local cache first, falling back to the server
/// only when it is not cached. Fast on a weak connection.
Future<DocumentSnapshot<Map<String, dynamic>>> getCacheFirst(
  DocumentReference<Map<String, dynamic>> ref,
) async {
  try {
    final cached = await ref.get(const GetOptions(source: Source.cache));
    if (cached.exists) return cached;
  } on FirebaseException {
    // Not in cache: fall through to the default (server, then cache).
  }
  return ref.get();
}

/// Same as [getCacheFirst] for queries.
Future<QuerySnapshot<Map<String, dynamic>>> queryCacheFirst(
  Query<Map<String, dynamic>> query,
) async {
  try {
    final cached = await query.get(const GetOptions(source: Source.cache));
    if (cached.docs.isNotEmpty) return cached;
  } on FirebaseException {
    // Fall through.
  }
  return query.get();
}

DateTime readDate(Object? value) => switch (value) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  _ => DateTime.fromMillisecondsSinceEpoch(0),
};

double readDouble(Object? value) => (value as num?)?.toDouble() ?? 0;
