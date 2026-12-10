import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

class LibrariesPage extends StatefulWidget {
  const LibrariesPage({super.key});

  @override
  State<LibrariesPage> createState() => _LibrariesPageState();
}

class _LibrariesPageState extends State<LibrariesPage> {
  final _searchController = TextEditingController();

  String _search = '';

  final List<Map<String, String>> _libraries = [
    {
      'name': 'Toronto Reference Library',
      'address': '789 Yonge Street, Toronto',
      'district': 'Downtown',
      'description': 'Une grande bibliothèque de référence avec des espaces de recherche et de lecture.',
      'type': 'Bibliothèque de référence',
    },
    {
      'name': 'Fort York Library',
      'address': '190 Fort York Boulevard, Toronto',
      'district': 'Fort York',
      'description': 'Une bibliothèque moderne proposant des espaces de lecture et de travail.',
      'type': 'Bibliothèque publique',
    },
    {
      'name': 'North York Central Library',
      'address': '5120 Yonge Street, Toronto',
      'district': 'North York',
      'description': 'Un centre culturel avec une vaste collection de livres et des ressources numériques.',
      'type': 'Bibliothèque centrale',
    },
    {
      'name': 'Lillian H. Smith Library',
      'address': '239 College Street, Toronto',
      'district': 'Downtown',
      'description': 'Une bibliothèque proposant notamment des collections spécialisées pour la jeunesse.',
      'type': 'Bibliothèque publique',
    },
    {
      'name': 'Bloor Gladstone Library',
      'address': '1101 Bloor Street West, Toronto',
      'district': 'West Toronto',
      'description': 'Une bibliothèque historique associant architecture traditionnelle et espaces modernes.',
      'type': 'Bibliothèque publique',
    },
    {
      'name': 'Scarborough Civic Centre Library',
      'address': '156 Borough Drive, Toronto',
      'district': 'Scarborough',
      'description': 'Un espace contemporain consacré à la lecture, aux études et à la découverte.',
      'type': 'Bibliothèque publique',
    },
  ];

  List<Map<String, String>> get _filteredLibraries {
    return _libraries.where((library) {
      return library.values.any(
        (value) => value.toLowerCase().contains(_search),
      );
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openLink(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened) {
        throw Exception('Impossible d’ouvrir le lien');
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ouvrir le lien')),
      );
    }
  }

  Future<void> _openLocation(String address) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address,
    });

    await _openLink(uri);
  }

  Future<void> _openWebsite() async {
    await _openLink(Uri.parse('https://www.torontopubliclibrary.ca/branches/'));
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF263449), Color(0xFF0F172A)],
        ),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.account_balance_rounded,
            color: AppTheme.secondary,
            size: 50,
          ),
          const SizedBox(height: 20),
          const Text(
            'EXPLORER TORONTO',
            style: TextStyle(
              color: AppTheme.secondary,
              letterSpacing: 4,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Découvrez les bibliothèques',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Trouvez votre prochain espace de lecture, '
            'de découverte et de connaissance.',
            style: TextStyle(color: Colors.white54, fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 25),
          Wrap(
            spacing: 20,
            runSpacing: 15,
            children: [
              _buildStat(
                Icons.account_balance_outlined,
                '${_libraries.length}',
                'Bibliothèques',
              ),
              _buildStat(Icons.location_city, 'Toronto', 'Ontario, Canada'),
              _buildStat(Icons.public, 'Public', 'Réseau municipal'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.secondary, size: 28),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _search = value.trim().toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Rechercher une bibliothèque ou un quartier...',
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
    );
  }

  Widget _buildLibraryCard(Map<String, String> library) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.2)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 135,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF58452B),
                  Color(0xFF263449),
                  Color(0xFF080F1E),
                ],
              ),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.account_balance_rounded,
                    color: AppTheme.secondary,
                    size: 75,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      library['district']!,
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    library['type']!,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    library['name']!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppTheme.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          library['address']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    library['description']!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const Spacer(),
                  const Divider(color: Colors.white12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openLocation(library['address']!),
                          icon: const Icon(Icons.map_outlined, size: 19),
                          label: const Text('Localisation'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        tooltip: 'Site officiel et horaires',
                        onPressed: _openWebsite,
                        icon: const Icon(
                          Icons.language,
                          color: AppTheme.secondary,
                          size: 27,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final libraries = _filteredLibraries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bibliothèques'),
        actions: [
          IconButton(
            tooltip: 'Toronto Public Library',
            onPressed: _openWebsite,
            icon: const Icon(Icons.public),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1200
                ? 3
                : constraints.maxWidth >= 750
                ? 2
                : 1;

            return SingleChildScrollView(
              padding: EdgeInsets.all(constraints.maxWidth < 600 ? 15 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 25),
                  _buildSearch(),
                  const SizedBox(height: 25),
                  Text(
                    '${libraries.length} bibliothèque(s) trouvée(s)',
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (libraries.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off,
                              color: Colors.white38,
                              size: 60,
                            ),
                            SizedBox(height: 15),
                            Text('Aucune bibliothèque trouvée'),
                          ],
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: libraries.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        mainAxisExtent: 410,
                      ),
                      itemBuilder: (context, index) {
                        return _buildLibraryCard(libraries[index]);
                      },
                    ),
                  const SizedBox(height: 30),
                  const Center(
                    child: Text(
                      'Toronto Public Library • BibliOApp',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
