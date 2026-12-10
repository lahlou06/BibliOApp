import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../database/database_helper.dart';
import '../models/user.dart';

class SessionService {
  static final SessionService instance = SessionService._init();

  SessionService._init();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _tokenKey = 'biblio_session_token';
  static const String _emailKey = 'biblio_remembered_email';

  Future<void> _prepareDatabase() async {
    final db = await DatabaseHelper.instance.database;

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        token_hash TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL,
        expires_at TEXT NOT NULL,
        FOREIGN KEY (user_id)
          REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
  }

  String _generateToken() {
    final random = Random.secure();

    final bytes = List<int>.generate(32, (_) => random.nextInt(256));

    return base64UrlEncode(bytes);
  }

  Future<String> _hashToken(String token) async {
    final hash = await Sha256().hash(utf8.encode(token));

    return base64UrlEncode(hash.bytes);
  }

  Future<void> saveSession(User user) async {
    await clearSession();
    await _prepareDatabase();

    final db = await DatabaseHelper.instance.database;

    final token = _generateToken();
    final tokenHash = await _hashToken(token);

    final expiresAt = DateTime.now().add(const Duration(days: 30));

    await db.insert('sessions', {
      'token_hash': tokenHash,
      'user_id': user.id!,
      'expires_at': expiresAt.toIso8601String(),
    });

    try {
      await _storage.write(key: _emailKey, value: user.email);

      await _storage.write(key: _tokenKey, value: token);
    } catch (_) {
      await db.delete(
        'sessions',
        where: 'token_hash = ?',
        whereArgs: [tokenHash],
      );

      rethrow;
    }
  }

  Future<User?> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null) {
      return null;
    }

    await _prepareDatabase();

    final db = await DatabaseHelper.instance.database;

    final tokenHash = await _hashToken(token);

    final result = await db.rawQuery(
      '''
      SELECT users.*, sessions.expires_at
      FROM sessions
      JOIN users ON users.id = sessions.user_id
      WHERE sessions.token_hash = ?
      LIMIT 1
      ''',
      [tokenHash],
    );

    if (result.isEmpty) {
      await clearSession();
      return null;
    }

    final expiresAt = DateTime.tryParse(result.first['expires_at'] as String);

    if (expiresAt == null || !expiresAt.isAfter(DateTime.now())) {
      await clearSession();
      return null;
    }

    return User.fromMap(result.first);
  }

  Future<String?> getRememberedEmail() async {
    return _storage.read(key: _emailKey);
  }

  Future<void> clearSession() async {
    final token = await _storage.read(key: _tokenKey);

    if (token != null) {
      await _prepareDatabase();

      final db = await DatabaseHelper.instance.database;
      final tokenHash = await _hashToken(token);

      await db.delete(
        'sessions',
        where: 'token_hash = ?',
        whereArgs: [tokenHash],
      );
    }

    await _storage.delete(key: _tokenKey);
  }

  Future<void> forgetAccount() async {
    await clearSession();
    await _storage.delete(key: _emailKey);
  }

  Future<void> revokeUserSessions(int userId) async {
    await _prepareDatabase();

    final db = await DatabaseHelper.instance.database;

    await db.delete('sessions', where: 'user_id = ?', whereArgs: [userId]);
  }
}
