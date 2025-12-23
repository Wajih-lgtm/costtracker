import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/incident_status.dart';

final filterProvider = StateProvider<IncidentFilter>((ref) => IncidentFilter());

class IncidentFilter {
  String? projectId;
  String? siteId;
  String? wbsId;
  String? type;
  String? severity;
  IncidentStatus? status;
  DateTimeRange? dateRange;
  String? reporter;

  IncidentFilter({
    this.projectId,
    this.siteId,
    this.wbsId,
    this.type,
    this.severity,
    this.status,
    this.dateRange,
    this.reporter,
  });

  IncidentFilter copyWith({
    String? projectId,
    String? siteId,
    String? wbsId,
    String? type,
    String? severity,
    IncidentStatus? status,
    DateTimeRange? dateRange,
    String? reporter,
  }) {
    return IncidentFilter(
      projectId: projectId ?? this.projectId,
      siteId: siteId ?? this.siteId,
      wbsId: wbsId ?? this.wbsId,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      dateRange: dateRange ?? this.dateRange,
      reporter: reporter ?? this.reporter,
    );
  }
}

class IncidentFilterDialog extends ConsumerWidget {
  const IncidentFilterDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(filterProvider);

    return AlertDialog(
      title: const Text('Filter Incidents'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: filter.projectId,
              decoration: const InputDecoration(labelText: 'Project ID'),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(projectId: value);
              },
            ),
            TextFormField(
              initialValue: filter.siteId,
              decoration: const InputDecoration(labelText: 'Site ID'),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(siteId: value);
              },
            ),
            TextFormField(
              initialValue: filter.wbsId,
              decoration: const InputDecoration(labelText: 'WBS ID'),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(wbsId: value);
              },
            ),
            DropdownButtonFormField<String>(
              value: filter.type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: ['Error', 'Waste', 'All']
                  .map((label) => DropdownMenuItem(
                        value: label == 'All' ? null : label,
                        child: Text(label),
                      ))
                  .toList(),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(type: value);
              },
            ),
            TextFormField(
              initialValue: filter.severity,
              decoration: const InputDecoration(labelText: 'Severity'),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(severity: value);
              },
            ),
            DropdownButtonFormField<IncidentStatus?>(
              value: filter.status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: ['All', ...IncidentStatus.values.map((e) => e.name)]
                  .map((label) => DropdownMenuItem(
                        value: label == 'All' ? null : IncidentStatus.values.firstWhere((e) => e.name == label),
                        child: Text(label),
                      ))
                  .toList(),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(status: value);
              },
            ),
            ListTile(
              title: const Text('Date Range'),
              subtitle: Text(filter.dateRange == null
                  ? 'Any'
                  : '${DateFormat.yMd().format(filter.dateRange!.start)} - ${DateFormat.yMd().format(filter.dateRange!.end)}'),
              onTap: () async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  ref.read(filterProvider.notifier).state = filter.copyWith(dateRange: picked);
                }
              },
            ),
            TextFormField(
              initialValue: filter.reporter,
              decoration: const InputDecoration(labelText: 'Reporter'),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state = filter.copyWith(reporter: value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ref.read(filterProvider.notifier).state = IncidentFilter(); // Reset filter
            Navigator.of(context).pop();
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
