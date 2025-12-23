import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('can create and retrieve a project', () async {
    final projectId = await database.into(database.localProjects).insert(
        const LocalProjectsCompanion(name: Value('Test Project')),
        );

    final project = await database.select(database.localProjects).getSingle();

    expect(project.id, equals(projectId));
    expect(project.name, equals('Test Project'));
  });

  test('can create and retrieve an incident', () async {
    final projectId = await database.into(database.localProjects).insert(
          const LocalProjectsCompanion(name: Value('Test Project')),
        );

    final incidentId = await database.into(database.localIncidents).insert(
          LocalIncidentsCompanion.insert(
            title: 'Test Incident',
            description: 'This is a test incident',
            projectId: projectId,
          ),
        );

    final incident = await database.select(database.localIncidents).getSingle();

    expect(incident.id, equals(incidentId));
    expect(incident.title, equals('Test Incident'));
    expect(incident.projectId, equals(projectId));
  });

  test('can add an item to the outbox queue', () async {
    await database.into(database.outboxQueue).insert(
          const OutboxQueueCompanion(
            url: Value('/incidents'),
            payload: Value('{"title":"Test"}'),
            status: Value('pending'),
            retryCount: Value(0),
            idempotencyKey: Value('key-1'),
          ),
        );

    final outboxItem = await database.select(database.outboxQueue).getSingle();

    expect(outboxItem.url, equals('/incidents'));
    expect(outboxItem.status, equals('pending'));
  });
}
