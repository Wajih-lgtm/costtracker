
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/master_data_table.dart';

// Dummy site data
final siteListProvider = Provider<List<Map<String, String>>>((ref) {
  return [
    {'name': 'Site A', 'id': 'S123', 'location': 'Location A'},
    {'name': 'Site B', 'id': 'S456', 'location': 'Location B'},
    {'name': 'Site C', 'id': 'S789', 'location': 'Location C'},
  ];
});

// Provider to hold the search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider to filter the sites based on the search query
final filteredSitesProvider = Provider<List<Map<String, String>>>((ref) {
  final sites = ref.watch(siteListProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.isEmpty) {
    return sites;
  }

  return sites.where((site) {
    return site['name']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
        site['id']!.toLowerCase().contains(searchQuery.toLowerCase());
  }).toList();
});

class SitesScreen extends ConsumerWidget {
  const SitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredSites = ref.watch(filteredSitesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sites'),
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
                    DataColumn(label: Text('Site Name')),
                    DataColumn(label: Text('Site ID')),
                    DataColumn(label: Text('Location')),
                  ],
                  rows: filteredSites.map((site) {
                    return DataRow(cells: [
                      DataCell(Text(site['name']!)),
                      DataCell(Text(site['id']!)),
                      DataCell(Text(site['location']!)),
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
