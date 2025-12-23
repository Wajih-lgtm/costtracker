import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/incident_model.dart';
import '../../domain/incident_status.dart';
import '../widgets/incident_filter_dialog.dart';

// Dummy data for now
final incidentsProvider = Provider.autoDispose<List<Incident>>((ref) {
  return [
    Incident(
      id: '1',
      title: 'Concrete Spill',
      description: 'A small spill of concrete occurred on site B.',
      status: IncidentStatus.submitted,
      statusHistory: [IncidentStatus.draft, IncidentStatus.submitted],
      reporter: 'John Doe',
      cost: 500.0,
      projectId: 'P-123',
      siteId: 'S-456',
      type: 'Waste',
      severity: 'Low',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
    Incident(
      id: '2',
      title: 'Safety Violation',
      description: 'Worker seen without a helmet.',
      status: IncidentStatus.pmApproved,
      statusHistory: [
        IncidentStatus.draft,
        IncidentStatus.submitted,
        IncidentStatus.pmApproved
      ],
      reporter: 'Jane Smith',
      cost: 0.0,
      projectId: 'P-123',
      siteId: 'S-789',
      type: 'Error',
      severity: 'Medium',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    Incident(
      id: '3',
      title: 'Incorrect material delivery',
      description: 'Received wrong type of steel beams.',
      status: IncidentStatus.financePending,
      statusHistory: [
        IncidentStatus.draft,
        IncidentStatus.submitted,
        IncidentStatus.pmApproved,
        IncidentStatus.financePending
      ],
      reporter: 'Peter Jones',
      cost: 2500.0,
      projectId: 'P-456',
      siteId: 'S-456',
      type: 'Error',
      severity: 'High',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      dueDate: DateTime.now().subtract(const Duration(days: 1)), // Overdue
    ),
  ];
});

enum IncidentSortBy {
  newest,
  highestCost,
  slaOverdue,
}

final sortProvider = StateProvider<IncidentSortBy>((ref) => IncidentSortBy.newest);

final filteredAndSortedIncidentsProvider = Provider.autoDispose<List<Incident>>((ref) {
  final incidents = ref.watch(incidentsProvider);
  final filter = ref.watch(filterProvider);
  final sortBy = ref.watch(sortProvider);

  final filteredIncidents = incidents.where((incident) {
    final projectIdMatch = filter.projectId == null ||
        incident.projectId?.toLowerCase().contains(filter.projectId!.toLowerCase() ?? '') == true;
    final siteIdMatch = filter.siteId == null ||
        incident.siteId?.toLowerCase().contains(filter.siteId!.toLowerCase() ?? '') == true;
    final wbsIdMatch =
        filter.wbsId == null || incident.wbsId?.toLowerCase().contains(filter.wbsId!.toLowerCase() ?? '') == true;
    final typeMatch = filter.type == null || incident.type == filter.type;
    final severityMatch = filter.severity == null ||
        incident.severity?.toLowerCase().contains(filter.severity!.toLowerCase() ?? '') == true;
    final statusMatch = filter.status == null || incident.status == filter.status;
    final dateRangeMatch = filter.dateRange == null ||
        (incident.createdAt!.isAfter(filter.dateRange!.start) &&
            incident.createdAt!.isBefore(filter.dateRange!.end));
    final reporterMatch = filter.reporter == null ||
        incident.reporter?.toLowerCase().contains(filter.reporter!.toLowerCase() ?? '') == true;

    return projectIdMatch &&
        siteIdMatch &&
        wbsIdMatch &&
        typeMatch &&
        severityMatch &&
        statusMatch &&
        dateRangeMatch &&
        reporterMatch;
  }).toList();

  switch (sortBy) {
    case IncidentSortBy.newest:
      filteredIncidents.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
      break;
    case IncidentSortBy.highestCost:
      filteredIncidents.sort((a, b) => (b.cost ?? 0).compareTo(a.cost ?? 0));
      break;
    case IncidentSortBy.slaOverdue:
      filteredIncidents.sort((a, b) {
        final aOverdue = a.dueDate != null && a.dueDate!.isBefore(DateTime.now());
        final bOverdue = b.dueDate != null && b.dueDate!.isBefore(DateTime.now());
        if (aOverdue && !bOverdue) return -1;
        if (!aOverdue && bOverdue) return 1;
        if (a.dueDate == null && b.dueDate != null) return 1; 
        if (a.dueDate != null && b.dueDate == null) return -1; 
        if (a.dueDate != null && b.dueDate != null) return a.dueDate!.compareTo(b.dueDate!); 
        return a.createdAt!.compareTo(b.createdAt!); 
      });
      break;
  }

  return filteredIncidents;
});

class IncidentsListScreen extends ConsumerWidget {
  const IncidentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidents = ref.watch(filteredAndSortedIncidentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incidents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const IncidentFilterDialog(),
              );
            },
          ),
          PopupMenuButton<IncidentSortBy>(
            onSelected: (sort) {
              ref.read(sortProvider.notifier).state = sort;
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: IncidentSortBy.newest,
                child: Text('Newest'),
              ),
              const PopupMenuItem(
                value: IncidentSortBy.highestCost,
                child: Text('Highest Cost'),
              ),
              const PopupMenuItem(
                value: IncidentSortBy.slaOverdue,
                child: Text('SLA Overdue'),
              ),
            ],
          ),
        ],
      ),
      body: incidents.isEmpty
          ? const Center(
              child: Text('No incidents found matching your criteria.'),
            )
          : ListView.builder(
              itemCount: incidents.length,
              itemBuilder: (context, index) {
                final incident = incidents[index];
                final isOverdue = incident.dueDate != null && incident.dueDate!.isBefore(DateTime.now());
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(incident.title ?? 'No Title', style: const TextStyle(fontWeight: FontWeight.bold),),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${incident.projectId} - ${incident.siteId} | ${incident.type}'),
                        Text('Reported by: ${incident.reporter}'),
                        Text('Created: ${DateFormat.yMd().add_jm().format(incident.createdAt!)}')
                      ],
                    ),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '\$${incident.cost?.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isOverdue ? Colors.red.shade100 : Theme.of(context).chipTheme.backgroundColor,
                            borderRadius: BorderRadius.circular(10)
                          ),
                          child: Text(incident.status.name, style: TextStyle(color: isOverdue ? Colors.red.shade900: null, fontSize: 12),),
                        ),
                      ],
                    ),
                    onTap: () {
                      context.go('/incidents/${incident.id}');
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/incidents/create'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
