import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'book_seed.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final directory = await getApplicationDocumentsDirectory();

    final path = join(directory.path, 'biblio_app.db');

    return await openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        created_at TEXT NOT NULL
      )
    ''');

    await _createBooksTable(db);
    await _insertInitialBooks(db);
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createBooksTable(db);
      await _insertInitialBooks(db);
    }
  }

  Future<void> _createBooksTable(Database db) async {
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        publication_year INTEGER NOT NULL,
        pages INTEGER NOT NULL CHECK (pages > 0),
        color INTEGER NOT NULL,
        height REAL NOT NULL CHECK (height > 0),
        stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_books_title ON books(title)
    ''');

    await db.execute('''
      CREATE INDEX idx_books_category ON books(category)
    ''');
  }

  Future<void> _insertInitialBooks(Database db) async {
    final batch = db.batch();

    for (final book in BookSeed.books) {
      final data = book.toMap();

      data.remove('id');

      batch.insert('books', data);
    }

    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _database;

    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}