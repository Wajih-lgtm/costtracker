import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';
import 'package:myapp/src/data/repositories/outbox_repository.dart';

class SyncService {
  final OutboxRepository _outboxRepository;
  final Dio _dio;

  SyncService(this._outboxRepository, this._dio);

  Future<void> processQueue() async {
    final pendingItems = await _outboxRepository.getPendingItems();
    for (final item in pendingItems) {
      if (item.status == 'pending') { // Only process pending items
        await _sendRequest(item);
      }
    }
  }

  Future<void> _sendRequest(OutboxQueueData item) async {
    try {
      final response = await _dio.post(
        item.url,
        data: jsonDecode(item.payload),
        options: Options(headers: {'Idempotency-Key': item.idempotencyKey}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _outboxRepository.updateItem(item.copyWith(status: 'synced'));
      } else if (response.statusCode == 409) {
        // Handle conflict by marking as synced to avoid retries
        // The server-side should have the correct data
        await _outboxRepository.updateItem(item.copyWith(status: 'synced'));
      } else {
        _handleFailedItem(item);
      }
    } catch (e) {
      _handleFailedItem(item);
    }
  }

  void _handleFailedItem(OutboxQueueData item) {
    final newRetryCount = item.retryCount + 1;
    if (newRetryCount > 5) {
      _outboxRepository.updateItem(item.copyWith(status: 'failed'));
    } else {
      final backoffTime = pow(2, newRetryCount) * 1000;
      final updatedItem = item.copyWith(
        retryCount: newRetryCount,
        lastAttemptAt: Value(DateTime.now().add(
          Duration(milliseconds: backoffTime.toInt()),
        )),
      );
      _outboxRepository.updateItem(updatedItem);
    }
  }

  Future<void> retryFailedItem(OutboxQueueData item) async {
    final updatedItem = item.copyWith(status: 'pending', retryCount: 0, lastAttemptAt: Value(null));
    await _outboxRepository.updateItem(updatedItem);
    await processQueue(); // Re-process the queue
  }

  Future<void> retryAllFailedItems() async {
    final failedItems = await _outboxRepository.getFailedItems();
    for (final item in failedItems) {
      await retryFailedItem(item);
    }
  }
}
