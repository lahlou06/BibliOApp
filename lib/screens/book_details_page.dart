import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/user.dart';
import '../services/book_service.dart';
import '../services/loan_service.dart';
import '../services/favorite_service.dart';
import '../theme/app_theme.dart';

class BookDetailsPage extends StatefulWidget {
  final Book book;
  final User? user;

  const BookDetailsPage({
    super.key,
    required this.book,
    this.user,
  });

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  bool _isOpen = false;
  bool _isHovered = false;

  late Book _book;
  bool _isFavorite = false;
  bool _hasLoan = false;
  bool _isBusy = true;

  Book get book => _book;

  @override
  void initState() {
    super.initState();
    _book = widget.book;
    _loadState();
  }

  Future<void> _loadState() async {
    try {
      final userId = widget.user?.id;
      final bookId = book.id!;

      final updatedBook =
          await BookService.instance.getBookById(bookId);

      final favorite = userId != null &&
          await FavoriteService.instance.isFavorite(userId, bookId);

      final loan = userId != null &&
          await LoanService.instance.hasActiveLoan(userId, bookId);

      if (!mounted) return;

      setState(() {
        _book = updatedBook ?? _book;
        _isFavorite = favorite;
        _hasLoan = loan;
        _isBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showMessage(e.toString());
    }
  }

  Future<void> _borrowBook() async {
    final userId = widget.user?.id;

    if (userId == null) {
      _showMessage('Veuillez vous connecter');
      return;
    }

    if (_isBusy) return;

    setState(() => _isBusy = true);

    try {
      await LoanService.instance.borrowBook(userId, book.id!);

      if (!mounted) return;

      _showMessage('Livre emprunté avec succès pour 14 jours');

      await _loadState();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showMessage(e.toString());
    }
  }

  Future<void> _toggleFavorite() async {
    final userId = widget.user?.id;

    if (userId == null) {
      _showMessage('Veuillez vous connecter');
      return;
    }

    if (_isBusy) return;

    setState(() => _isBusy = true);

    try {
      if (_isFavorite) {
        await FavoriteService.instance.removeFavorite(
          userId,
          book.id!,
        );
      } else {
        await FavoriteService.instance.addFavorite(
          userId,
          book.id!,
        );
      }

      if (!mounted) return;

      _showMessage(
        _isFavorite
            ? 'Livre retiré des favoris'
            : 'Livre ajouté aux favoris',
      );

      await _loadState();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showMessage(e.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildBookCover() {
    final color = Color(book.color);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isOpen = !_isOpen;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          transformAlignment: Alignment.centerLeft,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(
              _isOpen ? -0.65 : (_isHovered ? -0.20 : -0.08),
            ),
          width: 250,
          height: 350,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: AppTheme.secondary.withValues(alpha: 0.20),
                blurRadius: 45,
                spreadRadius: 5,
              ),
              const BoxShadow(
                color: Colors.black87,
                blurRadius: 25,
                offset: Offset(15, 15),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.lerp(color, Colors.black, 0.8)!,
                      color,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        Color.lerp(color, Colors.black, 0.55)!,
                      ],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppTheme.secondary,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: _isOpen
                          ? Container(
                              key: const ValueKey('open'),
                              color: const Color(0xFFF5E6C8),
                              padding: const EdgeInsets.all(12),
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Text(
                                      book.title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontFamily: 'Georgia',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    const Divider(color: Colors.brown),
                                    Text(
                                      book.description,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontFamily: 'Georgia',
                                        fontSize: 12,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(
                              key: const ValueKey('closed'),
                              children: [
                                const SizedBox(height: 15),
                                const Icon(
                                  Icons.auto_stories_rounded,
                                  color: AppTheme.secondary,
                                  size: 45,
                                ),
                                const SizedBox(height: 15),
                                const Divider(
                                  color: AppTheme.secondary,
                                ),
                                Expanded(
                                  child: Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: SizedBox(
                                        width: 155,
                                        child: Text(
                                          book.title,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 25,
                                            fontFamily: 'Georgia',
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFF5E6C8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const Divider(
                                  color: AppTheme.secondary,
                                ),
                                Text(
                                  book.author,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.secondary,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  '${book.publicationYear}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              Container(
                width: 15,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFB4A184),
                      Color(0xFFF8EBD2),
                      Color(0xFFD1BE9D),
                    ],
                  ),
                ),
                child: CustomPaint(
                  painter: _BookPagesPainter(),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisual() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 45,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const RadialGradient(
          radius: 0.85,
          colors: [
            Color(0xFF354052),
            Color(0xFF0F172A),
            Color(0xFF080F1E),
          ],
        ),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'APERÇU INTERACTIF',
            style: TextStyle(
              color: AppTheme.secondary,
              letterSpacing: 3,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 35),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: _buildBookCover(),
          ),
          const SizedBox(height: 35),
          Text(
            _isOpen
                ? 'Cliquez pour fermer le livre'
                : 'Cliquez pour ouvrir le livre',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppTheme.secondary,
            size: 25,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailability() {
    final color = book.isAvailable
        ? Colors.greenAccent
        : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            book.isAvailable
                ? Icons.check_circle_outline
                : Icons.cancel_outlined,
            color: color,
            size: 30,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.isAvailable
                      ? 'Disponible pour emprunt'
                      : 'Actuellement indisponible',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${book.stock} exemplaire(s) en stock',
                  style: const TextStyle(
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: AppTheme.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            book.category,
            style: const TextStyle(
              color: AppTheme.secondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          book.title,
          style: const TextStyle(
            color: AppTheme.secondary,
            fontSize: 38,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(
              Icons.person_outline,
              color: Colors.white54,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                book.author,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        _buildAvailability(),
        const SizedBox(height: 25),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildInfoCard(
              Icons.calendar_month_outlined,
              'Publication',
              '${book.publicationYear}',
            ),
            _buildInfoCard(
              Icons.menu_book_outlined,
              'Nombre de pages',
              '${book.pages}',
            ),
            _buildInfoCard(
              Icons.inventory_2_outlined,
              'Exemplaires',
              '${book.stock}',
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Text(
          'À propos du livre',
          style: TextStyle(
            color: AppTheme.secondary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          book.description,
          style: const TextStyle(
            fontSize: 16,
            height: 1.8,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 30),
        const Divider(color: Colors.white12),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton.icon(
            onPressed: !_isBusy && !_hasLoan && book.isAvailable
                ? _borrowBook
                : null,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text(
              'Emprunter ce livre',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.secondary,
              side: const BorderSide(
                color: AppTheme.secondary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _isBusy ? null : _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.redAccent : AppTheme.secondary,
            ),
            label: Text(
              _isFavorite
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du livre'),
        actions: [
          IconButton(
            tooltip: 'Fermer',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;

            return SingleChildScrollView(
              padding: EdgeInsets.all(wide ? 35 : 15),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1400,
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: _buildVisual(),
                            ),
                            const SizedBox(width: 40),
                            Expanded(
                              flex: 6,
                              child: _buildDetails(),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildVisual(),
                            const SizedBox(height: 30),
                            _buildDetails(),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BookPagesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x40857559)
      ..strokeWidth = 0.5;

    for (double x = 1; x < size.width; x += 2) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}