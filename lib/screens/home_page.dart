import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import '../theme/app_theme.dart';
import 'catalogue_page.dart';

class HomePage extends StatefulWidget {
  final User user;

  const HomePage({
    super.key,
    required this.user,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  List<Book> _books = [];

  bool _isLoading = true;
  String? _error;
  String _search = '';
  String _selectedCategory = 'Toutes';

  final List<String> _menuItems = [
    'Accueil',
    'Catalogue',
    'Bibliothèques',
    'Mes emprunts',
    'Mes favoris',
    'Mon profil',
  ];

  final List<IconData> _menuIcons = [
    Icons.home_rounded,
    Icons.auto_stories_rounded,
    Icons.local_library_rounded,
    Icons.bookmark_rounded,
    Icons.favorite_rounded,
    Icons.person_rounded,
  ];

  final List<String> _categoryOrder = [
    'Finances et richesse',
    'Business et entrepreneuriat',
    'Amour et romance',
    'Développement personnel',
    'Littérature et fiction',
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

        if (_selectedCategory != 'Toutes' &&
            !_categories.contains(_selectedCategory)) {
          _selectedCategory = 'Toutes';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Impossible de charger la bibliothèque';
        _isLoading = false;
      });

      debugPrint(error.toString());
    }
  }

  Future<void> _navigateTo(int index) async {
    switch (index) {
      case 0:
        return;

      case 1:
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CataloguePage(),
          ),
        );

        if (!mounted) return;

        await _loadBooks();
        break;

      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_menuItems[index]} : bientôt disponible',
            ),
          ),
        );
    }
  }

  List<String> get _categories {
    final categories =
        _books.map((book) => book.category).toSet();

    return [
      ..._categoryOrder.where(categories.contains),
      ...categories.where(
        (category) => !_categoryOrder.contains(category),
      ),
    ];
  }

  List<Book> get _filteredBooks {
    return _books.where((book) {
      final matchesSearch =
          book.title.toLowerCase().contains(_search) ||
          book.author.toLowerCase().contains(_search) ||
          book.category.toLowerCase().contains(_search);

      final matchesCategory =
          _selectedCategory == 'Toutes' ||
          book.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Finances et richesse':
        return Icons.account_balance_wallet_outlined;

      case 'Business et entrepreneuriat':
        return Icons.trending_up_rounded;

      case 'Amour et romance':
        return Icons.favorite_outline;

      case 'Développement personnel':
        return Icons.psychology_outlined;

      default:
        return Icons.auto_stories_outlined;
    }
  }

  Widget _buildSidebar({bool mobile = false}) {
    return Container(
      width: 235,
      color: AppTheme.primary,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 20,
                ),
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: AppTheme.secondary,
                    size: 45,
                  ),

                  const SizedBox(height: 12),

                  const Center(
                    child: Text(
                      'BibliOApp',
                      style: TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Center(
                    child: Text(
                      'BIBLIOTHÈQUE NUMÉRIQUE',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 9,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  ...List.generate(_menuItems.length, (index) {
                    final selected = index == 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: selected
                            ? AppTheme.secondary.withValues(
                                alpha: 0.12,
                              )
                            : Colors.transparent,
                        leading: Icon(
                          _menuIcons[index],
                          color: selected
                              ? AppTheme.secondary
                              : Colors.white54,
                        ),
                        title: Text(
                          _menuItems[index],
                          style: TextStyle(
                            color: selected
                                ? AppTheme.secondary
                                : Colors.white70,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        onTap: () {
                          if (mobile) {
                            Navigator.pop(context);
                          }

                          _navigateTo(index);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            const Divider(color: Colors.white12),

            ListTile(
              dense: true,
              leading: const CircleAvatar(
                backgroundColor: AppTheme.secondary,
                child: Icon(
                  Icons.person,
                  color: AppTheme.primary,
                ),
              ),
              title: Text(
                widget.user.name,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: const Text('Membre BibliOApp'),
            ),

            ListTile(
              dense: true,
              leading: const Icon(
                Icons.logout,
                color: Colors.redAccent,
              ),
              title: const Text(
                'Déconnexion',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () {
                if (mobile) {
                  Navigator.pop(context);
                }

                Navigator.pop(context);
              },
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppTheme.secondary,
            size: 28,
          ),

          const SizedBox(width: 12),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                label,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final availableBooks =
        _books.where((book) => book.isAvailable).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VOTRE ESPACE DE LECTURE',
            style: TextStyle(
              color: AppTheme.secondary,
              fontSize: 11,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Bienvenue, ${widget.user.name}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Investissez dans votre esprit, découvrez votre prochaine lecture.',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 22),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildStat(
                Icons.menu_book_rounded,
                '${_books.length}',
                'Livres',
              ),

              _buildStat(
                Icons.category_outlined,
                '${_categories.length}',
                'Catégories',
              ),

              _buildStat(
                Icons.check_circle_outline,
                '$availableBooks',
                'Titres disponibles',
              ),
            ],
          ),

          const SizedBox(height: 22),

          ElevatedButton.icon(
            onPressed: () => _navigateTo(1),
            icon: const Icon(Icons.auto_stories_rounded),
            label: const Text('Explorer le catalogue'),
          ),

          const SizedBox(height: 22),

          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _search = value.trim().toLowerCase();
              });
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un livre, un auteur...',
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
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    final filters = ['Toutes', ..._categories];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: filters.map((category) {
        final selected = category == _selectedCategory;

        return ChoiceChip(
          selected: selected,
          showCheckmark: false,
          avatar: Icon(
            category == 'Toutes'
                ? Icons.apps_rounded
                : _categoryIcon(category),
            size: 17,
            color: selected
                ? AppTheme.primary
                : AppTheme.secondary,
          ),
          label: Text(category),
          labelStyle: TextStyle(
            color: selected
                ? AppTheme.primary
                : Colors.white70,
            fontWeight: FontWeight.w600,
          ),
          selectedColor: AppTheme.secondary,
          backgroundColor: AppTheme.surface,
          side: BorderSide(
            color: AppTheme.secondary.withValues(alpha: 0.25),
          ),
          onSelected: (_) {
            setState(() {
              _selectedCategory = category;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildCategoryHeader(
    String category,
    int count,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 25,
        bottom: 18,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTheme.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _categoryIcon(category),
              color: AppTheme.secondary,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Text(
              category,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondary,
              ),
            ),
          ),

          Text(
            '$count livres',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShelf(List<Book> books) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.woodDark,
          width: 7,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 25,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 12,
            decoration: const BoxDecoration(
              gradient: AppTheme.woodGradient,
            ),
          ),

          Container(
            height: 5,
            decoration: const BoxDecoration(
              gradient: AppTheme.goldGradient,
              boxShadow: [
                BoxShadow(
                  color: Color(0x66D4AF37),
                  blurRadius: 20,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),

          Container(
            height: 275,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF170D07),
                  Color(0xFF684326),
                  Color(0xFF392313),
                  Color(0xFF21140C),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WoodPainter(),
                  ),
                ),

                Positioned.fill(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: books.map((book) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: _Book3D(
                            key: ValueKey(book.id),
                            book: book,
                            icon: _categoryIcon(book.category),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(
            height: 12,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFB88752),
                  Color(0xFF85572F),
                ],
              ),
            ),
          ),

          Container(
            height: 24,
            decoration: const BoxDecoration(
              gradient: AppTheme.woodGradient,
              border: Border(
                top: BorderSide(
                  color: AppTheme.woodLight,
                  width: 2,
                ),
              ),
            ),
            child: CustomPaint(
              painter: _WoodPainter(),
              child: const SizedBox.expand(),
            ),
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

    final filteredBooks = _filteredBooks;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final padding =
              constraints.maxWidth < 600 ? 12.0 : 28.0;

          final availableWidth =
              constraints.maxWidth - (padding * 2) - 44;

          final booksPerShelf =
              (availableWidth / 135)
                  .floor()
                  .clamp(1, 12)
                  .toInt();

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),

                const SizedBox(height: 30),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Ma bibliothèque',
                        style: TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 26,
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

                const SizedBox(height: 8),

                Text(
                  '${filteredBooks.length} livres affichés',
                  style: const TextStyle(
                    color: Colors.white54,
                  ),
                ),

                const SizedBox(height: 20),

                _buildCategoryFilters(),

                const SizedBox(height: 10),

                if (filteredBooks.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 50,
                            color: Colors.white38,
                          ),

                          SizedBox(height: 15),

                          Text('Aucun livre trouvé'),
                        ],
                      ),
                    ),
                  ),

                for (final category in _categories)
                  if (filteredBooks.any(
                    (book) => book.category == category,
                  ))
                    ..._buildCategorySection(
                      category,
                      filteredBooks.where(
                        (book) => book.category == category,
                      ).toList(),
                      booksPerShelf,
                    ),

                const SizedBox(height: 25),

                const Center(
                  child: Text(
                    'BibliOApp — Le savoir est votre plus grande richesse',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildCategorySection(
    String category,
    List<Book> books,
    int booksPerShelf,
  ) {
    final shelfCount =
        (books.length / booksPerShelf).ceil();

    final balancedSize =
        (books.length / shelfCount).ceil();

    return [
      _buildCategoryHeader(
        category,
        books.length,
      ),

      for (
        int i = 0;
        i < books.length;
        i += balancedSize
      )
        _buildShelf(
          books.skip(i).take(balancedSize).toList(),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobile = constraints.maxWidth < 850;

        return Scaffold(
          appBar: mobile
              ? AppBar(
                  title: const Text('BibliOApp'),
                )
              : null,
          drawer: mobile
              ? Drawer(
                  child: _buildSidebar(mobile: true),
                )
              : null,
          body: Row(
            children: [
              if (!mobile) _buildSidebar(),

              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Book3D extends StatefulWidget {
  final Book book;
  final IconData icon;

  const _Book3D({
    super.key,
    required this.book,
    required this.icon,
  });

  @override
  State<_Book3D> createState() => _Book3DState();
}

class _Book3DState extends State<_Book3D> {
  bool _hovered = false;

  void _showBook() {
    final book = widget.book;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            book.title,
            style: const TextStyle(
              color: AppTheme.secondary,
              fontWeight: FontWeight.bold,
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
                    child: Container(
                      width: 100,
                      height: 130,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(book.color),
                            Color.lerp(
                              Color(book.color),
                              Colors.black,
                              0.5,
                            )!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: AppTheme.secondary,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 15,
                            offset: Offset(5, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.icon,
                        color: AppTheme.secondary,
                        size: 45,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  _detail('Auteur', book.author),

                  _detail('Catégorie', book.category),

                  _detail(
                    'Publication',
                    '${book.publicationYear}',
                  ),

                  _detail('Pages', '${book.pages}'),

                  _detail(
                    'Exemplaires disponibles',
                    '${book.stock}',
                  ),

                  const Divider(height: 30),

                  const Text(
                    'À propos du livre',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.secondary,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    book.description,
                    style: const TextStyle(height: 1.6),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Icon(
                        book.isAvailable
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: book.isAvailable
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),

                      const SizedBox(width: 8),

                      Text(
                        book.isAvailable
                            ? 'Disponible'
                            : 'Indisponible',
                        style: TextStyle(
                          color: book.isAvailable
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: const TextStyle(
                color: AppTheme.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),

            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final color = Color(book.color);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: GestureDetector(
        onTap: _showBook,
        child: Tooltip(
          message: '${book.title}\n${book.author}',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            transformAlignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..setTranslationRaw(
                0.0,
                _hovered ? -20.0 : 0.0,
                0.0,
              )
              ..rotateY(_hovered ? -0.22 : -0.06),
            width: 125,
            height: book.height.clamp(180.0, 240.0).toDouble(),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: _hovered
                      ? AppTheme.secondary.withValues(alpha: 0.45)
                      : Colors.black87,
                  blurRadius: _hovered ? 25 : 12,
                  offset: const Offset(7, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color.lerp(
                          color,
                          Colors.black,
                          0.65,
                        )!,
                        color,
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(5),
                    ),
                  ),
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
                          Color.lerp(
                            color,
                            Colors.black,
                            0.5,
                          )!,
                        ],
                      ),
                      border: Border.all(
                        color: AppTheme.secondary.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.secondary.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            widget.icon,
                            size: 25,
                            color: AppTheme.secondary,
                          ),

                          const SizedBox(height: 8),

                          const Divider(
                            color: AppTheme.secondary,
                          ),

                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: 85,
                                  child: Text(
                                    book.title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFFF5E6C8),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Georgia',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            book.author,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white70,
                            ),
                          ),

                          const Divider(
                            color: AppTheme.secondary,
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
                  width: 9,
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
                    painter: _PagesPainter(),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WoodPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x18E5B980)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double y = 4; y < size.height; y += 9) {
      final path = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(
          size.width * 0.3,
          y + 3,
          size.width * 0.6,
          y,
        )
        ..quadraticBezierTo(
          size.width * 0.8,
          y - 3,
          size.width,
          y + 1,
        );

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _PagesPainter extends CustomPainter {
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