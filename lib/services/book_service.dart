import '../database/database_helper.dart';
import '../models/book.dart';

class BookService {
  static final BookService instance = BookService._init();

  BookService._init();

  // Récupérer tous les livres
  Future<List<Book>> getAllBooks() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'books',
      orderBy: 'id ASC',
    );

    return result.map((map) => Book.fromMap(map)).toList();
  }

  // Récupérer un livre par son identifiant
  Future<Book?> getBookById(int id) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Book.fromMap(result.first);
  }

  // Ajouter un livre
  Future<int> addBook(Book book) async {
    final db = await DatabaseHelper.instance.database;

    final data = book.toMap();
    data.remove('id');

    return await db.insert('books', data);
  }

  // Modifier un livre
  Future<int> updateBook(Book book) async {
    if (book.id == null) {
      throw ArgumentError('Identifiant du livre manquant');
    }

    final db = await DatabaseHelper.instance.database;

    final data = book.toMap();
    data.remove('id');

    return await db.update(
      'books',
      data,
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  // Supprimer un livre
  Future<int> deleteBook(int id) async {
    final db = await DatabaseHelper.instance.database;

    return await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Rechercher par titre, auteur ou catégorie
  Future<List<Book>> searchBooks(String search) async {
    final db = await DatabaseHelper.instance.database;

    final keyword = '%${search.trim()}%';

    final result = await db.query(
      'books',
      where: '''
        title LIKE ?
        OR author LIKE ?
        OR category LIKE ?
      ''',
      whereArgs: [keyword, keyword, keyword],
      orderBy: 'title ASC',
    );

    return result.map((map) => Book.fromMap(map)).toList();
  }

  // Récupérer les livres d'une catégorie
  Future<List<Book>> getBooksByCategory(String category) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'books',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'title ASC',
    );

    return result.map((map) => Book.fromMap(map)).toList();
  }

  // Récupérer toutes les catégories
  Future<List<String>> getCategories() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
      SELECT DISTINCT category
      FROM books
      ORDER BY category ASC
    ''');

    return result.map((map) => map['category'] as String).toList();
  }

  // Compter tous les livres
  Future<int> getBookCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM books',
    );

    return result.first['total'] as int;
  }

  // Récupérer les livres disponibles
  Future<List<Book>> getAvailableBooks() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'books',
      where: 'stock > ?',
      whereArgs: [0],
      orderBy: 'title ASC',
    );

    return result.map((map) => Book.fromMap(map)).toList();
  }
}