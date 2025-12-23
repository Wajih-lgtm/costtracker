import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';

import '../../../../main.dart';

class AuthNotifier extends Notifier<String?> {
  final _storage = const FlutterSecureStorage();
  late AppDatabase _db;

  @override
  String? build() {
    _db = ref.watch(appDatabaseProvider);
    _loadInitialState();
    return null;
  }

  void _loadInitialState() async {
    final token = await _storage.read(key: 'jwt');
    if (token != null && !JwtDecoder.isExpired(token)) {
      final decodedToken = JwtDecoder.decode(token);
      state = decodedToken['role'];
    } else {
      state = null;
    }
  }

  Future<void> login(String email, String password) async {
    // Mock login
    String? role;
    if (email == 'admin' && password == 'password') {
      role = 'admin';
    } else if (email == 'finance' && password == 'password') {
      role = 'finance';
    } else if (email == 'user' && password == 'password') {
      role = 'user';
    }

    if (role != null) {
      await _storage.write(key: 'jwt', value: _createMockToken(role));
      state = role;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt');
    await _db.reset();
    state = null;
  }

  bool get isLoggedIn => state != null;

  String? get userRole => state;

  String _createMockToken(String role) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiry = now + 3600; // 1 hour expiry
    const header = '{"alg":"none","typ":"JWT"}';
    final payload =
        '{"sub":"1234567890","name":"Mock User","role":"$role","iat":$now,"exp":$expiry}';

    final encodedHeader = base64Url.encode(utf8.encode(header));
    final encodedPayload = base64Url.encode(utf8.encode(payload));

    return '$encodedHeader.$encodedPayload.';
  }
}
