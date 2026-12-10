import '../database/database_helper.dart';
import '../models/book.dart';

class FavoriteService {
  FavoriteService._();

  static final FavoriteService instance = FavoriteService._();

  Future<void> addFavorite(int userId, int bookId) async {
    final db = await DatabaseHelper.instance.database;

    await db.rawInsert(
      '''
      INSERT OR IGNORE INTO favorites
      (user_id, book_id, created_at)
      VALUES (?, ?, ?)
      ''',
      [userId, bookId, DateTime.now().toIso8601String()],
    );
  }

  Future<void> removeFavorite(int userId, int bookId) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'favorites',
      where: 'user_id = ? AND book_id = ?',
      whereArgs: [userId, bookId],
    );
  }

  Future<bool> isFavorite(int userId, int bookId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'favorites',
      where: 'user_id = ? AND book_id = ?',
      whereArgs: [userId, bookId],
    );

    return result.isNotEmpty;
  }

  Future<List<Book>> getFavorites(int userId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT books.*
      FROM books
      JOIN favorites ON books.id = favorites.book_id
      WHERE favorites.user_id = ?
      ORDER BY favorites.created_at DESC
      ''',
      [userId],
    );

    return result.map((map) => Book.fromMap(map)).toList();
  }
}
