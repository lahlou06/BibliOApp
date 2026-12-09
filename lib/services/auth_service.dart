import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import '../database/database_helper.dart';
import '../models/user.dart';

class AuthService {
  static final AuthService instance = AuthService._init();

  AuthService._init();

  final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );

  String _generateSalt() {
    final random = Random.secure();

    final bytes = List<int>.generate(
      32,
      (_) => random.nextInt(256),
    );

    return base64Encode(bytes);
  }

  Future<String> _hashPassword(
    String password,
    String salt,
  ) async {
    final secretKey = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: base64Decode(salt),
    );

    final bytes = await secretKey.extractBytes();

    return base64Encode(bytes);
  }

  Future<bool> emailExists(String email) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (name.trim().isEmpty || normalizedEmail.isEmpty) {
      throw Exception('Veuillez remplir tous les champs');
    }

    if (password.length < 6) {
      throw Exception('Le mot de passe doit contenir au moins 6 caractères');
    }

    if (await emailExists(normalizedEmail)) {
      throw Exception('Cette adresse courriel est déjà utilisée');
    }

    final db = await DatabaseHelper.instance.database;

    final salt = _generateSalt();
    final passwordHash = await _hashPassword(password, salt);
    final createdAt = DateTime.now().toIso8601String();

    final id = await db.insert(
      'users',
      {
        'name': name.trim(),
        'email': normalizedEmail,
        'password_hash': passwordHash,
        'salt': salt,
        'role': 'user',
        'created_at': createdAt,
      },
    );

    return User(
      id: id,
      name: name.trim(),
      email: normalizedEmail,
      role: 'user',
      createdAt: createdAt,
    );
  }

  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    final userData = result.first;

    final salt = userData['salt'] as String;
    final savedHash = userData['password_hash'] as String;

    final enteredHash = await _hashPassword(password, salt);

    if (!_compareHashes(enteredHash, savedHash)) {
      return null;
    }

    return User.fromMap(userData);
  }

  bool _compareHashes(String first, String second) {
    final a = base64Decode(first);
    final b = base64Decode(second);

    if (a.length != b.length) {
      return false;
    }

    int difference = 0;

    for (int i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }

    return difference == 0;
  }

  Future<User?> getUserById(int id) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first);
  }
}