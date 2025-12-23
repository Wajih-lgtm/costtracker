
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/master_data_table.dart';

// Dummy wbs item data
final wbsItemListProvider = Provider<List<Map<String, String>>>((ref) {
  return [
    {'name': 'WBS Item A', 'id': 'W123', 'description': 'Description A'},
    {'name': 'WBS Item B', 'id': 'W456', 'description': 'Description B'},
    {'name': 'WBS Item C', 'id': 'W789', 'description': 'Description C'},
  ];
});

// Provider to hold the search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider to filter the wbs items based on the search query
final filteredWbsItemsProvider = Provider<List<Map<String, String>>>((ref) {
  final wbsItems = ref.watch(wbsItemListProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.isEmpty) {
    return wbsItems;
  }

  return wbsItems.where((wbsItem) {
    return wbsItem['name']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
        wbsItem['id']!.toLowerCase().contains(searchQuery.toLowerCase());
  }).toList();
});

class WbsItemsScreen extends ConsumerWidget {
  const WbsItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredWbsItems = ref.watch(filteredWbsItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WBS Items'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (query) {
                        ref.read(searchQueryProvider.notifier).state = query;
                      },
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () {
                      // Handle filter action
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              Expanded(
                child: MasterDataTable(
                  columns: const [
                    DataColumn(label: Text('WBS Item Name')),
                    DataColumn(label: Text('WBS Item ID')),
                    DataColumn(label: Text('Description')),
                  ],
                  rows: filteredWbsItems.map((wbsItem) {
                    return DataRow(cells: [
                      DataCell(Text(wbsItem['name']!)),
                      DataCell(Text(wbsItem['id']!)),
                      DataCell(Text(wbsItem['description']!)),
                    ]);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
