import '../database/database_helper.dart';

class LoanService {
  LoanService._();

  static final LoanService instance = LoanService._();

  Future<void> borrowBook(int userId, int bookId) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final existing = await txn.query(
        'loans',
        where: 'user_id = ? AND book_id = ? AND status = ?',
        whereArgs: [userId, bookId, 'active'],
      );

      if (existing.isNotEmpty) {
        throw Exception('Vous avez déjà emprunté ce livre');
      }

      final updated = await txn.rawUpdate(
        'UPDATE books SET stock = stock - 1 WHERE id = ? AND stock > 0',
        [bookId],
      );

      if (updated == 0) {
        throw Exception('Ce livre est indisponible');
      }

      final now = DateTime.now();
      final dueDate = now.add(const Duration(days: 14));

      await txn.insert('loans', {
        'user_id': userId,
        'book_id': bookId,
        'borrowed_at': now.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'status': 'active',
      });
    });
  }

  Future<void> returnBook(int userId, int loanId) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final loans = await txn.query(
        'loans',
        where: 'id = ? AND user_id = ? AND status = ?',
        whereArgs: [loanId, userId, 'active'],
      );

      if (loans.isEmpty) {
        throw Exception('Emprunt introuvable');
      }

      final bookId = loans.first['book_id'];

      await txn.update(
        'loans',
        {
          'status': 'returned',
          'returned_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [loanId],
      );

      await txn.rawUpdate(
        'UPDATE books SET stock = stock + 1 WHERE id = ?',
        [bookId],
      );
    });
  }

  Future<List<Map<String, dynamic>>> getLoans(int userId) async {
    final db = await DatabaseHelper.instance.database;

    return db.rawQuery(
      '''
      SELECT loans.*, books.title, books.author, books.color
      FROM loans
      JOIN books ON loans.book_id = books.id
      WHERE loans.user_id = ?
      ORDER BY loans.borrowed_at DESC
      ''',
      [userId],
    );
  }

  Future<bool> hasActiveLoan(int userId, int bookId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'loans',
      where: 'user_id = ? AND book_id = ? AND status = ?',
      whereArgs: [userId, bookId, 'active'],
    );

    return result.isNotEmpty;
  }
}