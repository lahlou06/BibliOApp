import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import '../theme/app_theme.dart';
import 'book_form_page.dart';

class CataloguePage extends StatefulWidget {
  const CataloguePage({super.key});

  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
  final _searchController = TextEditingController();

  List<Book> _books = [];

  bool _isLoading = true;
  String? _error;

  String _search = '';
  String _selectedCategory = 'Toutes';
  String _selectedSort = 'Titre A-Z';

  final List<String> _sortOptions = [
    'Titre A-Z',
    'Titre Z-A',
    'Auteur',
    'Plus récents',
    'Plus anciens',
    'Stock disponible',
  ];

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final books = await BookService.instance.getAllBooks();

      if (!mounted) return;

      setState(() {
        _books = books;
        _isLoading = false;

        if (!_categories.contains(_selectedCategory)) {
          _selectedCategory = 'Toutes';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Impossible de charger le catalogue';
        _isLoading = false;
      });

      debugPrint(error.toString());
    }
  }

  List<String> get _categories {
    final categories =
        _books.map((book) => book.category).toSet().toList();

    categories.sort();

    return ['Toutes', ...categories];
  }

  List<Book> get _filteredBooks {
    final books = _books.where((book) {
      final matchesSearch =
          book.title.toLowerCase().contains(_search) ||
          book.author.toLowerCase().contains(_search);

      final matchesCategory =
          _selectedCategory == 'Toutes' ||
          book.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    switch (_selectedSort) {
      case 'Titre Z-A':
        books.sort(
          (a, b) => b.title.toLowerCase().compareTo(
                a.title.toLowerCase(),
              ),
        );
        break;

      case 'Auteur':
        books.sort(
          (a, b) => a.author.toLowerCase().compareTo(
                b.author.toLowerCase(),
              ),
        );
        break;

      case 'Plus récents':
        books.sort(
          (a, b) => b.publicationYear.compareTo(a.publicationYear),
        );
        break;

      case 'Plus anciens':
        books.sort(
          (a, b) => a.publicationYear.compareTo(b.publicationYear),
        );
        break;

      case 'Stock disponible':
        books.sort(
          (a, b) => b.stock.compareTo(a.stock),
        );
        break;

      default:
        books.sort(
          (a, b) => a.title.toLowerCase().compareTo(
                b.title.toLowerCase(),
              ),
        );
    }

    return books;
  }

  void _showMessage(
    String message, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            error ? Colors.red.shade800 : Colors.green.shade800,
      ),
    );
  }

  Future<void> _openBookForm({Book? book}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => BookFormPage(book: book),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadBooks();

      if (!mounted) return;

      _showMessage(
        book == null
            ? 'Livre ajouté avec succès'
            : 'Livre modifié avec succès',
      );
    }
  }

  Future<void> _deleteBook(Book book) async {
    final id = book.id;

    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Supprimer le livre',
            style: TextStyle(color: Colors.redAccent),
          ),
          content: Text(
            'Voulez-vous vraiment supprimer "${book.title}" ?\n\n'
            'Cette action est irréversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    try {
      final deleted = await BookService.instance.deleteBook(id);

      if (deleted == 0) {
        throw Exception('Livre introuvable');
      }

      if (!mounted) return;

      await _loadBooks();

      if (!mounted) return;

      _showMessage('Livre supprimé avec succès');
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Impossible de supprimer le livre',
        error: true,
      );
    }
  }

  void _showBookDetails(Book book) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            book.title,
            style: const TextStyle(
              color: AppTheme.secondary,
            ),
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: _buildCover(
                      book,
                      width: 130,
                      height: 190,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text('Auteur : ${book.author}'),
                  const SizedBox(height: 10),
                  Text('Catégorie : ${book.category}'),
                  const SizedBox(height: 10),
                  Text('Publication : ${book.publicationYear}'),
                  const SizedBox(height: 10),
                  Text('Nombre de pages : ${book.pages}'),
                  const SizedBox(height: 10),
                  Text('Stock : ${book.stock}'),
                  const Divider(height: 30),
                  const Text(
                    'Description',
                    style: TextStyle(
                      color: AppTheme.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    book.description,
                    style: const TextStyle(height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStat(
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppTheme.secondary,
            size: 30,
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final totalStock = _books.fold<int>(
      0,
      (total, book) => total + book.stock,
    );

    final available =
        _books.where((book) => book.isAvailable).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1E293B),
            Color(0xFF101827),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GESTION DE LA BIBLIOTHÈQUE',
            style: TextStyle(
              color: AppTheme.secondary,
              fontSize: 11,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Catalogue des livres',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Explorez et gérez votre collection de livres.',
            style: TextStyle(
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 25),
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              _buildStat(
                Icons.auto_stories,
                '${_books.length}',
                'Titres',
              ),
              _buildStat(
                Icons.inventory_2_outlined,
                '$totalStock',
                'Exemplaires',
              ),
              _buildStat(
                Icons.check_circle_outline,
                '$available',
                'Titres disponibles',
              ),
              _buildStat(
                Icons.category_outlined,
                '${_categories.length - 1}',
                'Catégories',
              ),
            ],
          ),
          const SizedBox(height: 25),
          ElevatedButton.icon(
            onPressed: () => _openBookForm(),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un livre'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _search = value.trim().toLowerCase();
            });
          },
          decoration: InputDecoration(
            hintText: 'Rechercher par titre ou auteur...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _searchController.clear();

                      setState(() {
                        _search = '';
                      });
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 15),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;

            final categoryField = DropdownButtonFormField<String>(
              key: ValueKey(_selectedCategory),
              initialValue: _selectedCategory,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(
                    category,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            );

            final sortField = DropdownButtonFormField<String>(
              initialValue: _selectedSort,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Trier par',
                prefixIcon: Icon(Icons.sort),
              ),
              items: _sortOptions.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedSort = value;
                  });
                }
              },
            );

            return wide
                ? Row(
                    children: [
                      Expanded(child: categoryField),
                      const SizedBox(width: 15),
                      Expanded(child: sortField),
                    ],
                  )
                : Column(
                    children: [
                      categoryField,
                      const SizedBox(height: 15),
                      sortField,
                    ],
                  );
          },
        ),
      ],
    );
  }

  Widget _buildCover(
    Book book, {
    double width = 90,
    double height = 130,
  }) {
    final color = Color(book.color);

    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 12,
            offset: Offset(5, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            color: Color.lerp(color, Colors.black, 0.6),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color,
                    Color.lerp(color, Colors.black, 0.45)!,
                  ],
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.secondary.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 5),
                    const Icon(
                      Icons.auto_stories,
                      color: AppTheme.secondary,
                      size: 20,
                    ),
                    const Divider(
                      color: AppTheme.secondary,
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          book.title,
                          textAlign: TextAlign.center,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontFamily: 'Georgia',
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF5E6C8),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '${book.publicationYear}',
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: 6,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFB4A184),
                  Color(0xFFF8EBD2),
                  Color(0xFFD1BE9D),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockBadge(Book book) {
    final color = book.stock == 0
        ? Colors.redAccent
        : book.stock <= 2
            ? Colors.orangeAccent
            : Colors.greenAccent;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        book.stock == 0
            ? 'Indisponible'
            : '${book.stock} en stock',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBookCard(Book book) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.18),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _showBookDetails(book),
                child: _buildCover(book),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      book.category,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${book.publicationYear} • ${book.pages} pages',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildStockBadge(book),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          const Divider(color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'Voir les détails',
                onPressed: () => _showBookDetails(book),
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: AppTheme.secondary,
                ),
              ),
              IconButton(
                tooltip: 'Modifier',
                onPressed: () => _openBookForm(book: book),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Colors.lightBlueAccent,
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                onPressed: () => _deleteBook(book),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppTheme.secondary,
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 15),
            Text(_error!),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadBooks,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final books = _filteredBooks;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1500
            ? 4
            : constraints.maxWidth >= 1100
                ? 3
                : constraints.maxWidth >= 700
                    ? 2
                    : 1;

        return SingleChildScrollView(
          padding: EdgeInsets.all(
            constraints.maxWidth < 600 ? 12 : 25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),
              _buildFilters(),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${books.length} livres trouvés',
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Actualiser',
                    onPressed: _loadBooks,
                    icon: const Icon(
                      Icons.refresh,
                      color: AppTheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              if (books.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 55,
                          color: Colors.white38,
                        ),
                        SizedBox(height: 15),
                        Text('Aucun livre trouvé'),
                      ],
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: books.length,
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 260,
                  ),
                  itemBuilder: (context, index) {
                    return _buildBookCard(books[index]);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: _buildContent(),
      ),
    );
  }
}