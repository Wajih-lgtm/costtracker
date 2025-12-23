import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';
import 'package:myapp/src/data/repositories/outbox_repository.dart';
import 'package:myapp/src/features/auth/services/auth_service.dart';
import 'package:myapp/src/router.dart';
import 'package:myapp/src/services/sync_service.dart';

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => AppDatabase.connect(),
);

final dioProvider = Provider<Dio>((ref) => Dio());

final outboxRepositoryProvider = Provider<OutboxRepository>(
  (ref) => OutboxRepository(ref.watch(appDatabaseProvider)),
);

final authServiceProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    ref.watch(outboxRepositoryProvider),
    ref.watch(dioProvider),
  ),
);

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authServiceProvider);
    return MaterialApp.router(
      title: 'Flutter Core Packages Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English, no country code
        Locale('es', ''), // Spanish, no country code
      ],
    );
  }
}
