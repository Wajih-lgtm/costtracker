import 'package:drift/drift.dart';
import 'connection.dart' as impl;

part 'app_database.g.dart';

// Tables
class LocalUsers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get email => text()();
}

class LocalProjects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class LocalSites extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get projectId => integer().references(LocalProjects, #id)();
}

class LocalWbsItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get projectId => integer().references(LocalProjects, #id)();
}

class LocalIncidents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  IntColumn get projectId => integer().references(LocalProjects, #id)();
}

class LocalAttachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text()();
  IntColumn get incidentId => integer().references(LocalIncidents, #id)();
}

class OutboxQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text()();
  TextColumn get payload => text()();
  TextColumn get status => text()();
  IntColumn get retryCount => integer()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get idempotencyKey => text()();
}

class SyncState extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  IntColumn get lastSynced => integer()();
}

@DriftDatabase(
  tables: [
    LocalUsers,
    LocalProjects,
    LocalSites,
    LocalWbsItems,
    LocalIncidents,
    LocalAttachments,
    OutboxQueue,
    SyncState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor e) : super(e);
  AppDatabase.connect() : this(impl.constructDb().executor);

  @override
  int get schemaVersion => 1;

  Future<void> reset() {
    return transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Migration logic for future versions
    },
    beforeOpen: (details) async {
      if (details.wasCreated) {
        // Seed data for offline testing
        await into(localUsers).insert(
          LocalUsersCompanion.insert(
            name: 'Test User',
            email: 'test@example.com',
          ),
        );
        final projectId = await into(
          localProjects,
        ).insert(LocalProjectsCompanion.insert(name: 'Test Project'));
        await into(localSites).insert(
          LocalSitesCompanion.insert(name: 'Test Site', projectId: projectId),
        );
        await into(localWbsItems).insert(
          LocalWbsItemsCompanion.insert(
            name: 'Test WBS Item',
            projectId: projectId,
          ),
        );
        final incidentId = await into(localIncidents).insert(
          LocalIncidentsCompanion.insert(
            title: 'Test Incident',
            description: 'This is a test incident.',
            projectId: projectId,
          ),
        );
        await into(localAttachments).insert(
          LocalAttachmentsCompanion.insert(
            path: '/test/path',
            incidentId: incidentId,
          ),
        );
      }
    },
  );
}
