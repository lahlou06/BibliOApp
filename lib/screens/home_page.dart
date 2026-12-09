import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';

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

  final List<Map<String, dynamic>> _books = [
    {
      'title': 'Le Petit Prince',
      'author': 'Antoine de Saint-Exupéry',
      'color': const Color(0xFF174C75),
      'height': 190.0,
    },
    {
      'title': 'L’Étranger',
      'author': 'Albert Camus',
      'color': const Color(0xFF7B2431),
      'height': 215.0,
    },
    {
      'title': '1984',
      'author': 'George Orwell',
      'color': const Color(0xFF244D3C),
      'height': 205.0,
    },
    {
      'title': 'Les Misérables',
      'author': 'Victor Hugo',
      'color': const Color(0xFF63462D),
      'height': 230.0,
    },
    {
      'title': 'Le Comte de Monte-Cristo',
      'author': 'Alexandre Dumas',
      'color': const Color(0xFF42316D),
      'height': 220.0,
    },
    {
      'title': 'L’Alchimiste',
      'author': 'Paulo Coelho',
      'color': const Color(0xFF966B24),
      'height': 195.0,
    },
    {
      'title': 'Harry Potter',
      'author': 'J. K. Rowling',
      'color': const Color(0xFF243B55),
      'height': 225.0,
    },
    {
      'title': 'La Peste',
      'author': 'Albert Camus',
      'color': const Color(0xFF713D28),
      'height': 210.0,
    },
  ];

  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSidebar() {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppTheme.primary,
        border: Border(
          right: BorderSide(
            color: Color(0xFF334155),
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 35),

          const Icon(
            Icons.auto_stories_rounded,
            color: AppTheme.secondary,
            size: 48,
          ),

          const SizedBox(height: 12),

          const Text(
            'BibliOApp',
            style: TextStyle(
              color: AppTheme.secondary,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'BIBLIOTHÈQUE NUMÉRIQUE',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 40),

          ...List.generate(_menuItems.length, (index) {
            final selected = index == 0;

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: selected
                    ? AppTheme.secondary.withValues(alpha: 0.12)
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
                  if (index != 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${_menuItems[index]} : bientôt disponible',
                        ),
                      ),
                    );
                  }
                },
              ),
            );
          }),

          const Spacer(),

          const Divider(color: Colors.white12),

          ListTile(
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
            leading: const Icon(
              Icons.logout,
              color: Colors.redAccent,
            ),
            title: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VOTRE ESPACE DE LECTURE',
          style: TextStyle(
            color: AppTheme.secondary,
            fontSize: 12,
            letterSpacing: 3,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Bienvenue, ${widget.user.name}',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Explorez votre bibliothèque et découvrez votre prochaine lecture.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 25),

        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _search = value.toLowerCase().trim();
            });
          },
          decoration: const InputDecoration(
            hintText: 'Rechercher un livre ou un auteur...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
      ],
    );
  }

  Widget _buildShelf(List<Map<String, dynamic>> books) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      decoration: BoxDecoration(
        color: const Color(0xFF21150E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.woodDark,
          width: 8,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 25,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 8,
            decoration: const BoxDecoration(
              gradient: AppTheme.goldGradient,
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
                  Color(0xFF1C1009),
                  Color(0xFF59391F),
                  Color(0xFF29190F),
                ],
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: books.map((book) {
                  return _Book3D(
                    title: book['title'] as String,
                    author: book['author'] as String,
                    color: book['color'] as Color,
                    height: book['height'] as double,
                  );
                }).toList(),
              ),
            ),
          ),

          Container(
            height: 25,
            decoration: const BoxDecoration(
              gradient: AppTheme.woodGradient,
              border: Border(
                top: BorderSide(
                  color: AppTheme.woodLight,
                  width: 3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredBooks = _books.where((book) {
      return book['title']
              .toString()
              .toLowerCase()
              .contains(_search) ||
          book['author']
              .toString()
              .toLowerCase()
              .contains(_search);
    }).toList();

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.backgroundGradient,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 40),

                    const Text(
                      'Ma bibliothèque',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.secondary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${filteredBooks.length} livres disponibles',
                      style: const TextStyle(
                        color: Colors.white54,
                      ),
                    ),

                    const SizedBox(height: 25),

                    if (filteredBooks.isEmpty)
                      const Center(
                        child: Text('Aucun livre trouvé'),
                      ),

                    for (
                      int i = 0;
                      i < filteredBooks.length;
                      i += 4
                    )
                      _buildShelf(
                        filteredBooks.skip(i).take(4).toList(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Book3D extends StatefulWidget {
  final String title;
  final String author;
  final Color color;
  final double height;

  const _Book3D({
    required this.title,
    required this.author,
    required this.color,
    required this.height,
  });

  @override
  State<_Book3D> createState() => _Book3DState();
}

class _Book3DState extends State<_Book3D> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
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
        onTap: () {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(widget.title),
                content: Text('Auteur : ${widget.author}'),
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
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          transform: Matrix4.identity()
            ..setTranslationRaw(
              0.0,
              _hovered ? -18.0 : 0.0,
              0.0,
            ),
          margin: const EdgeInsets.only(right: 15),
          width: 135,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(7),
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? AppTheme.secondary.withValues(alpha: 0.4)
                    : Colors.black54,
                blurRadius: _hovered ? 25 : 12,
                offset: const Offset(6, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                decoration: BoxDecoration(
                  color: Color.lerp(
                    widget.color,
                    Colors.black,
                    0.5,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                  ),
                ),
              ),

              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        widget.color,
                        Color.lerp(
                          widget.color,
                          Colors.black,
                          0.45,
                        )!,
                      ],
                    ),
                    border: Border.all(
                      color: AppTheme.secondary.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.auto_stories,
                        color: AppTheme.secondary,
                        size: 27,
                      ),

                      const SizedBox(height: 12),

                      Container(
                        height: 1,
                        color: AppTheme.secondary,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF5E6C8),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        widget.author,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        height: 1,
                        color: AppTheme.secondary,
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                width: 8,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFF4E6CA),
                      Color(0xFFAD9976),
                      Color(0xFFE6D8BB),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}