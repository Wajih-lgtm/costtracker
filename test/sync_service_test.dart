import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';
import 'package:myapp/src/data/repositories/outbox_repository.dart';
import 'package:myapp/src/services/sync_service.dart';

import 'sync_service_test.mocks.dart';

@GenerateMocks([OutboxRepository, Dio])
void main() {
  late SyncService syncService;
  late MockOutboxRepository mockOutboxRepository;
  late MockDio mockDio;

  setUp(() {
    mockOutboxRepository = MockOutboxRepository();
    mockDio = MockDio();
    syncService = SyncService(mockOutboxRepository, mockDio);
  });

  group('SyncService', () {
    final testItem = OutboxQueueData(
      id: 1,
      url: 'https://api.example.com/incidents',
      payload: jsonEncode({'title': 'Test Incident'}),
      status: 'pending',
      retryCount: 0,
      idempotencyKey: 'test-key',
    );

    test('processQueue sends pending items and updates status to synced on success', () async {
      // Arrange
      when(mockOutboxRepository.getPendingItems()).thenAnswer((_) async => [testItem]);
      when(mockDio.post(
        any,
        data: anyNamed('data'),
        options: anyNamed('options'),
      )).thenAnswer(
        (_) async => Response(requestOptions: RequestOptions(), statusCode: 201),
      );
      when(mockOutboxRepository.updateItem(any)).thenAnswer((_) async {});

      // Act
      await syncService.processQueue();

      // Assert
      verify(mockDio.post(
        testItem.url,
        data: jsonDecode(testItem.payload),
        options: anyNamed('options'),
      )).called(1);

      final verification = verify(mockOutboxRepository.updateItem(captureAny));
      verification.called(1);
      final captured = verification.captured.single as OutboxQueueData;
      expect(captured.status, 'synced');
    });

    test('processQueue handles failed items and updates status to failed after max retries', () async {
      // Arrange
      final failedItem = testItem.copyWith(retryCount: 5);
      when(mockOutboxRepository.getPendingItems()).thenAnswer((_) async => [failedItem]);
      when(mockDio.post(
        any,
        data: anyNamed('data'),
        options: anyNamed('options'),
      )).thenThrow(DioException(requestOptions: RequestOptions()));

      // Act
      await syncService.processQueue();

      // Assert
      final verification = verify(mockOutboxRepository.updateItem(captureAny));
       verification.called(1);
      final captured = verification.captured.single as OutboxQueueData;
      expect(captured.status, 'failed');
    });

    test('retryAllFailedItems fetches failed items and re-queues them as pending', () async {
      // Arrange
      final failedItem = testItem.copyWith(status: 'failed');
      when(mockOutboxRepository.getFailedItems()).thenAnswer((_) async => [failedItem]);
      when(mockOutboxRepository.updateItem(any)).thenAnswer((_) async {});
      // Add this stub to handle the call to processQueue within retryFailedItem
      when(mockOutboxRepository.getPendingItems()).thenAnswer((_) async => []);

      // Act
      await syncService.retryAllFailedItems();

      // Assert
      final verification = verify(mockOutboxRepository.updateItem(captureAny));
      verification.called(1);
      final captured = verification.captured.single as OutboxQueueData;
      expect(captured.status, 'pending');
      expect(captured.retryCount, 0);
    });
  });
}
