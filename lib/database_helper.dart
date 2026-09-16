import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'product_model.dart';

/// Singleton helper that manages the local SQLite database for products.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  static Future<Database>? _initFuture;

  /// Increments whenever products are inserted or deleted so listeners reload.
  final ValueNotifier<int> productsVersion = ValueNotifier<int>(0);

  Future<Database> get database async {
    if (_database != null) return _database!;
    _initFuture ??= _initDatabase();
    try {
      _database = await _initFuture!;
      return _database!;
    } catch (e) {
      _initFuture = null;
      rethrow;
    }
  }

  /// Returns the app-private directory where product images are stored.
  Future<Directory> getProductImagesDirectory() async {
    final dbPath = await getDatabasesPath();
    final imagesDir = Directory(p.join(p.dirname(dbPath), 'product_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'bekku_products.db');

    return openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        price TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        imagePath TEXT NOT NULL,
        sizes TEXT NOT NULL DEFAULT '',
        createdAt TEXT NOT NULL
      )
    ''');
    await _createIndexes(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // Remove the unused 'colors' column by recreating the table.
      // SQLite doesn't support DROP COLUMN on older Android versions.
      final columns = await db.rawQuery('PRAGMA table_info(products)');
      final hasColors = columns.any((col) => col['name'] == 'colors');
      if (hasColors) {
        await db.execute('''
          CREATE TABLE products_backup (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            price TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          INSERT INTO products_backup (id, title, price, description, category, imagePath, createdAt)
          SELECT id, title, price, description, category, imagePath, createdAt FROM products
        ''');
        await db.execute('DROP TABLE products');
        await db.execute('ALTER TABLE products_backup RENAME TO products');
      }
    }
    if (oldVersion < 4) {
      // Add sizes column for storing selected product sizes.
      final columns = await db.rawQuery('PRAGMA table_info(products)');
      final hasSizes = columns.any((col) => col['name'] == 'sizes');
      if (!hasSizes) {
        await db.execute(
          "ALTER TABLE products ADD COLUMN sizes TEXT NOT NULL DEFAULT ''",
        );
      }
    }
    if (oldVersion < 5) {
      await _createIndexes(db);
    }
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_category ON products(category)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_created_at ON products(createdAt DESC)',
    );
  }

  /// Escapes SQLite LIKE wildcards (`\`, `%`, `_`) in user search queries.
  static String _escapeLikeQuery(String query) {
    return query
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }

  // ─── CRUD OPERATIONS ──────────────────────────────────────────────

  /// Insert a new product and return its id.
  Future<int> insertProduct(Product product) async {
    final db = await database;
    final id = await db.insert('products', product.toMap());
    productsVersion.value++;
    return id;
  }

  /// Get all products, newest first.
  Future<List<Product>> getProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'createdAt DESC');
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  /// Get products filtered by [category], newest first.
  Future<List<Product>> getProductsByCategory(String category) async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  /// Search products by title (case-insensitive partial match).
  Future<List<Product>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getProducts();
    final db = await database;
    final escaped = _escapeLikeQuery(trimmed);
    final maps = await db.query(
      'products',
      where: "title LIKE ? ESCAPE '\\'",
      whereArgs: ['%$escaped%'],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  /// Delete a product by [id] and clean up any local image files owned by it.
  Future<int> deleteProduct(int id) async {
    final db = await database;
    final existing = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    final deletedCount = await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (deletedCount > 0 && existing.isNotEmpty) {
      final product = Product.fromMap(existing.first);
      await _cleanupProductImages(product.imageList);
      productsVersion.value++;
    }
    return deletedCount;
  }

  Future<void> _cleanupProductImages(List<String> imagePaths) async {
    if (imagePaths.isEmpty) return;
    try {
      final imagesDir = await getProductImagesDirectory();
      final imagesDirCanonical = p.canonicalize(imagesDir.path);
      for (final rawPath in imagePaths) {
        final canonicalFile = p.canonicalize(rawPath);
        if (p.isWithin(imagesDirCanonical, canonicalFile)) {
          final file = File(canonicalFile);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to clean up product images: $e');
    }
  }
}
