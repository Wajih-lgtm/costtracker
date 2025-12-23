import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';
import 'package:myapp/src/data/repositories/outbox_repository.dart';
import 'package:myapp/src/services/sync_service.dart';

import '../../../main.dart';

class SyncStatusScreen extends ConsumerWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outboxRepository = ref.watch(outboxRepositoryProvider);
    final syncService = ref.watch(syncServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync Pending',
            onPressed: () async {
              await syncService.processQueue();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<OutboxQueueData>>(
        stream: outboxRepository.watchAllItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No items to sync'));
          }

          final allItems = snapshot.data!;
          final pendingItems = allItems.where((i) => i.status == 'pending').toList();
          final syncedItems = allItems.where((i) => i.status == 'synced').toList();
          final failedItems = allItems.where((i) => i.status == 'failed').toList();

          return ListView(
            children: [
              _buildSection(context, 'Pending', pendingItems, syncService, ref),
              _buildSection(context, 'Synced', syncedItems, syncService, ref),
              _buildSection(context, 'Failed', failedItems, syncService, ref,
                  canRetry: true),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<OutboxQueueData> items,
    SyncService syncService,
    WidgetRef ref,
      {bool canRetry = false}
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 16.0, 8.0, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$title (${items.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (canRetry && items.isNotEmpty)
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry All'),
                  onPressed: () async {
                    await syncService.retryAllFailedItems();
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ).copyWith(
                    elevation: MaterialStateProperty.all(0),
                  ),
                ),
            ],
          ),
        ),
        const Divider(),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('None'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.url.split('/').last), // Show entity type
                subtitle: Text('Attempted: ${item.retryCount} times'),
                trailing: canRetry
                    ? IconButton(
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Retry',
                        onPressed: () async {
                          await syncService.retryFailedItem(item);
                        },
                      )
                    : null,
              );
            },
          ),
      ],
    );
  }
}
