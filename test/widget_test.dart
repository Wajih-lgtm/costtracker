import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';
import 'package:myapp/src/features/auth/services/auth_service.dart';
import 'package:myapp/src/screens/home_screen.dart';

// Mock for AuthNotifier that overrides the build method for testing
class MockAuthNotifier extends AuthNotifier {
  @override
  String? build() => 'user'; // Provide a mock user role for tests

  @override
  Future<void> logout() async {
    // Do nothing in mock
  }
}

void main() {
  // Create an in-memory database for testing
  late AppDatabase testDatabase;

  setUp(() {
    // Use an in-memory database for testing
    testDatabase = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await testDatabase.close();
  });

  testWidgets('HomeScreen has a title and renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Override the appDatabaseProvider to use the in-memory database
          appDatabaseProvider.overrideWithValue(testDatabase),
          // Override the authServiceProvider with a mock implementation
          authServiceProvider.overrideWith(MockAuthNotifier.new),
        ],
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    // Let the widget tree settle.
    await tester.pumpAndSettle();

    // Verify the title is found.
    expect(find.text('Offline First App'), findsOneWidget);

    // Verify user role is displayed.
    expect(find.text('User Role: user'), findsOneWidget);
  });
}
