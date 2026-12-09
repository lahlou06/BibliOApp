import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import '../theme/app_theme.dart';

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({
    super.key,
    this.book,
  });

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _yearController = TextEditingController();
  final _pagesController = TextEditingController();
  final _stockController = TextEditingController();

  bool _isLoading = false;

  String _selectedCategory = 'Finances et richesse';

  int _selectedColor = 0xFF5B21B6;

  final List<String> _categories = [
    'Finances et richesse',
    'Business et entrepreneuriat',
    'Amour et romance',
    'Développement personnel',
    'Littérature et fiction',
  ];

  final List<int> _colors = [
    0xFF5B21B6,
    0xFF14532D,
    0xFF991B1B,
    0xFF854D0E,
    0xFF1E3A8A,
    0xFF164E63,
    0xFF9D174D,
    0xFF334155,
    0xFF78350F,
    0xFF111827,
  ];

  bool get _isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();

    final book = widget.book;

    if (book != null) {
      _titleController.text = book.title;
      _authorController.text = book.author;
      _descriptionController.text = book.description;
      _yearController.text = book.publicationYear.toString();
      _pagesController.text = book.pages.toString();
      _stockController.text = book.stock.toString();

      _selectedCategory = book.category;
      _selectedColor = book.color;

      if (!_categories.contains(book.category)) {
        _categories.add(book.category);
      }

      if (!_colors.contains(book.color)) {
        _colors.add(book.color);
      }
    } else {
      _yearController.text = DateTime.now().year.toString();
      _stockController.text = '1';
    }

    _titleController.addListener(_refreshPreview);
    _authorController.addListener(_refreshPreview);
  }

  void _refreshPreview() {
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    _yearController.dispose();
    _pagesController.dispose();
    _stockController.dispose();

    super.dispose();
  }

  Future<void> _saveBook() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final book = Book(
        id: widget.book?.id,
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        publicationYear: int.parse(_yearController.text.trim()),
        pages: int.parse(_pagesController.text.trim()),
        stock: int.parse(_stockController.text.trim()),
        color: _selectedColor,
        height: widget.book?.height ?? 220.0,
      );

      if (_isEditing) {
        final updated = await BookService.instance.updateBook(book);

        if (updated == 0) {
          throw Exception('Livre introuvable');
        }
      } else {
        await BookService.instance.addBook(book);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur lors de l’enregistrement : $error',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        alignLabelWithHint: maxLines > 1,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Ce champ est obligatoire';
        }

        return null;
      },
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required int minimum,
    int? maximum,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: (value) {
        final number = int.tryParse(value?.trim() ?? '');

        if (number == null) {
          return 'Entrez un nombre valide';
        }

        if (number < minimum) {
          return 'Minimum : $minimum';
        }

        if (maximum != null && number > maximum) {
          return 'Maximum : $maximum';
        }

        return null;
      },
    );
  }

  Widget _buildCategoryField() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Catégorie',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: _categories.map((category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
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
  }

  Widget _buildColorPicker() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _colors.map((color) {
        final selected = color == _selectedColor;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = color;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Color(color),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? AppTheme.secondary
                    : Colors.white24,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected
                ? const Icon(
                    Icons.check,
                    color: AppTheme.secondary,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPreview() {
    final color = Color(_selectedColor);

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'APERÇU DE LA COUVERTURE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.secondary,
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 30),

          Container(
            width: 170,
            height: 250,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(-0.15),
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black87,
                  blurRadius: 25,
                  offset: Offset(12, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 13,
                  color: Color.lerp(
                    color,
                    Colors.black,
                    0.6,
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
                          color,
                          Color.lerp(
                            color,
                            Colors.black,
                            0.45,
                          )!,
                        ],
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.secondary,
                        ),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),

                          const Icon(
                            Icons.auto_stories,
                            color: AppTheme.secondary,
                            size: 35,
                          ),

                          const Divider(
                            color: AppTheme.secondary,
                          ),

                          Expanded(
                            child: Center(
                              child: Text(
                                _titleController.text.isEmpty
                                    ? 'Titre du livre'
                                    : _titleController.text,
                                textAlign: TextAlign.center,
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFF5E6C8),
                                ),
                              ),
                            ),
                          ),

                          Text(
                            _authorController.text.isEmpty
                                ? 'Nom de l’auteur'
                                : _authorController.text,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),

                          const Divider(
                            color: AppTheme.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Container(
                  width: 10,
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
          ),

          const SizedBox(height: 30),

          Text(
            _selectedCategory,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Personnalisez la couverture de votre livre',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white38,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: 0.2),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations du livre',
              style: TextStyle(
                color: AppTheme.secondary,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            _buildTextField(
              controller: _titleController,
              label: 'Titre du livre',
              icon: Icons.menu_book,
            ),

            const SizedBox(height: 18),

            _buildTextField(
              controller: _authorController,
              label: 'Auteur',
              icon: Icons.person_outline,
            ),

            const SizedBox(height: 18),

            _buildCategoryField(),

            const SizedBox(height: 18),

            _buildTextField(
              controller: _descriptionController,
              label: 'Description du livre',
              icon: Icons.description_outlined,
              maxLines: 5,
            ),

            const SizedBox(height: 18),

            _buildNumberField(
              controller: _yearController,
              label: 'Année de publication',
              icon: Icons.calendar_month,
              minimum: 1,
              maximum: DateTime.now().year,
            ),

            const SizedBox(height: 18),

            _buildNumberField(
              controller: _pagesController,
              label: 'Nombre de pages',
              icon: Icons.auto_stories,
              minimum: 1,
            ),

            const SizedBox(height: 18),

            _buildNumberField(
              controller: _stockController,
              label: 'Nombre d’exemplaires',
              icon: Icons.inventory_2_outlined,
              minimum: 0,
            ),

            const SizedBox(height: 25),

            const Text(
              'Couleur de la couverture',
              style: TextStyle(
                color: AppTheme.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 15),

            _buildColorPicker(),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveBook,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isLoading
                      ? 'Enregistrement...'
                      : _isEditing
                          ? 'Enregistrer les modifications'
                          : 'Ajouter le livre',
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _isLoading
                    ? null
                    : () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'Modifier un livre'
              : 'Ajouter un livre',
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;

            return SingleChildScrollView(
              padding: EdgeInsets.all(wide ? 30 : 15),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1200,
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: _buildForm(),
                            ),

                            const SizedBox(width: 25),

                            Expanded(
                              flex: 2,
                              child: _buildPreview(),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _buildPreview(),

                            const SizedBox(height: 25),

                            _buildForm(),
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