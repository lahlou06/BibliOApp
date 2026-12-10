class Book {
  final int? id;
  final String title;
  final String author;
  final String category;
  final String description;
  final int publicationYear;
  final int pages;
  final int color;
  final double height;
  final int stock;

  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.publicationYear,
    required this.pages,
    required this.color,
    required this.height,
    required this.stock,
  });

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      publicationYear: map['publication_year'] as int,
      pages: map['pages'] as int,
      color: map['color'] as int,
      height: (map['height'] as num).toDouble(),
      stock: map['stock'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'publication_year': publicationYear,
      'pages': pages,
      'color': color,
      'height': height,
      'stock': stock,
    };
  }

  bool get isAvailable => stock > 0;

  Book copyWith({
    int? id,
    String? title,
    String? author,
    String? category,
    String? description,
    int? publicationYear,
    int? pages,
    int? color,
    double? height,
    int? stock,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      description: description ?? this.description,
      publicationYear: publicationYear ?? this.publicationYear,
      pages: pages ?? this.pages,
      color: color ?? this.color,
      height: height ?? this.height,
      stock: stock ?? this.stock,
    );
  }
}
