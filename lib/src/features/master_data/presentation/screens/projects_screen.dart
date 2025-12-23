
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/master_data_table.dart';

// Dummy project data
final projectListProvider = Provider<List<Map<String, String>>>((ref) {
  return [
    {'name': 'Project A', 'id': '123', 'status': 'Active'},
    {'name': 'Project B', 'id': '456', 'status': 'Inactive'},
    {'name': 'Project C', 'id': '789', 'status': 'Active'},
  ];
});

// Provider to hold the search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider to filter the projects based on the search query
final filteredProjectsProvider = Provider<List<Map<String, String>>>((ref) {
  final projects = ref.watch(projectListProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.isEmpty) {
    return projects;
  }

  return projects.where((project) {
    return project['name']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
        project['id']!.toLowerCase().contains(searchQuery.toLowerCase());
  }).toList();
});

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredProjects = ref.watch(filteredProjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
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
                    DataColumn(label: Text('Project Name')),
                    DataColumn(label: Text('Project ID')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: filteredProjects.map((project) {
                    return DataRow(cells: [
                      DataCell(Text(project['name']!)),
                      DataCell(Text(project['id']!)),
                      DataCell(Text(project['status']!)),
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
