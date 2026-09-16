/// Data model representing a product stored in the local SQLite database.
class Product {
  final int? id;
  final String title;
  final String price;
  final String description;
  final String category;
  final String imagePath; // comma-separated local file paths on device
  final String sizes; // comma-separated size values (e.g. "S,M,L" or "40,41,42")
  final String? createdAt;

  const Product({
    this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imagePath,
    this.sizes = '',
    this.createdAt,
  });

  /// All non-empty image paths as a list.
  List<String> get imageList => imagePath
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  /// The first (primary) image path, used for product card thumbnails.
  String get primaryImage => imageList.isNotEmpty ? imageList.first : '';

  /// All selected sizes as a list.
  List<String> get sizeList => sizes
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Product copyWith({
    int? id,
    String? title,
    String? price,
    String? description,
    String? category,
    String? imagePath,
    String? sizes,
    String? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      description: description ?? this.description,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      sizes: sizes ?? this.sizes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert a [Product] to a Map for SQLite insertion.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'imagePath': imagePath,
      'sizes': sizes,
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  /// Create a [Product] from a SQLite row Map with safe type handling.
  factory Product.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    return Product(
      id: rawId is int ? rawId : int.tryParse(rawId?.toString() ?? ''),
      title: map['title']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      imagePath: map['imagePath']?.toString() ?? '',
      sizes: map['sizes']?.toString() ?? '',
      createdAt: map['createdAt']?.toString(),
    );
  }
}
