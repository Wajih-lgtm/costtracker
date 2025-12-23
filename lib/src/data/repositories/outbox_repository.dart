import 'package:drift/drift.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';

class OutboxRepository {
  final AppDatabase _db;

  OutboxRepository(this._db);

  Future<void> addToQueue({
    required String url,
    required String payload,
    required String idempotencyKey,
  }) async {
    await _db.into(_db.outboxQueue).insert(
          OutboxQueueCompanion.insert(
            url: url,
            payload: payload,
            idempotencyKey: idempotencyKey,
            status: 'pending',
            retryCount: 0,
          ),
        );
  }

  Future<List<OutboxQueueData>> getPendingItems() async {
    return (_db.select(
      _db.outboxQueue,
    )..where((tbl) => tbl.status.equals('pending'))).get();
  }
  
  Future<List<OutboxQueueData>> getFailedItems() async {
    return (_db.select(
      _db.outboxQueue,
    )..where((tbl) => tbl.status.equals('failed'))).get();
  }

  Future<void> updateItem(OutboxQueueData item) async {
    await _db.update(_db.outboxQueue).replace(item);
  }

  // Add this method to get all items for the UI
  Stream<List<OutboxQueueData>> watchAllItems() {
    return _db.select(_db.outboxQueue).watch();
  }
}
