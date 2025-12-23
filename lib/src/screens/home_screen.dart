import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/main.dart';

import '../data/datasources/local/app_database.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(appDatabaseProvider);
    final userRole = ref.watch(authServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline First App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.data_usage),
            onPressed: () => context.go('/master-data'),
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () => context.go('/sync-status'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.go('/logout'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text('User Role: ${userRole ?? 'Unknown'}'),
          ),
          ElevatedButton(
            onPressed: () => context.go('/incidents'),
            child: const Text('View Incidents'),
          ),
          Expanded(
            child: StreamBuilder<List<LocalProject>>(
              stream: db.select(db.localProjects).watch(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No projects found.'));
                } else {
                  final projects = snapshot.data!;
                  return ListView.builder(
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return ListTile(
                        title: Text(project.name),
                        subtitle: Text('ID: ${project.id}'),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/incidents/create'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
