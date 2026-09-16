import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Typed representation of a shopping cart line item.
class CartItem {
  const CartItem({
    required this.name,
    required this.price,
    required this.imagePath,
    this.size = '',
    this.quantity = 1,
    this.selected = true,
  });

  final String name;
  final int price;
  final String imagePath;
  final String size;
  final int quantity;
  final bool selected;

  CartItem copyWith({
    String? name,
    int? price,
    String? imagePath,
    String? size,
    int? quantity,
    bool? selected,
  }) {
    return CartItem(
      name: name ?? this.name,
      price: price ?? this.price,
      imagePath: imagePath ?? this.imagePath,
      size: size ?? this.size,
      quantity: quantity ?? this.quantity,
      selected: selected ?? this.selected,
    );
  }
}

/// Manages shopping cart items and totals across the app.
class CartService extends ChangeNotifier {
  CartService._internal() : _items = List<CartItem>.from(_defaultItems);

  static final CartService instance = CartService._internal();

  static const int deliveryFeeAmount = 21000;
  static const int maxQuantityPerItem = 99;

  static const List<CartItem> _defaultItems = [
    CartItem(
      name: 'Ambalador Java shirt',
      price: 200999,
      imagePath:
          'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=500&auto=format&fit=crop&q=60',
      size: 'M',
      quantity: 1,
      selected: false,
    ),
    CartItem(
      name: 'Matatabi shirt new',
      price: 182499,
      imagePath:
          'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=500&auto=format&fit=crop&q=60',
      size: 'L',
      quantity: 1,
      selected: false,
    ),
    CartItem(
      name: 'Radicall Enherit shoe',
      price: 420999,
      imagePath:
          'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=500&auto=format&fit=crop&q=60',
      size: '42',
      quantity: 1,
      selected: true,
    ),
    CartItem(
      name: 'Marveleous jacket',
      price: 629999,
      imagePath:
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500&auto=format&fit=crop&q=60',
      size: 'L',
      quantity: 1,
      selected: true,
    ),
  ];

  final List<CartItem> _items;

  UnmodifiableListView<CartItem> get items => UnmodifiableListView(_items);

  bool get allSelected =>
      _items.isNotEmpty && _items.every((item) => item.selected);

  bool get hasSelectedItems => _items.any((item) => item.selected);

  int get subtotal => _items
      .where((item) => item.selected)
      .fold(0, (sum, item) => sum + item.price * item.quantity);

  int get deliveryFee => hasSelectedItems ? deliveryFeeAmount : 0;

  int get total => subtotal + deliveryFee;

  /// Adds a product to the cart or increments its quantity if the same
  /// product and size are already present.
  void addItem({
    required String name,
    required int price,
    required String imagePath,
    String size = '',
  }) {
    final normalizedName = name.trim();
    final normalizedSize = size.trim();
    if (normalizedName.isEmpty || price < 0) return;

    final existingIndex = _items.indexWhere(
      (item) =>
          item.name == normalizedName && item.size == normalizedSize,
    );

    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      final nextQty = existing.quantity < maxQuantityPerItem
          ? existing.quantity + 1
          : maxQuantityPerItem;
      _items[existingIndex] = existing.copyWith(
        quantity: nextQty,
        selected: true,
      );
    } else {
      _items.insert(
        0,
        CartItem(
          name: normalizedName,
          price: price,
          imagePath: imagePath,
          size: normalizedSize,
          quantity: 1,
          selected: true,
        ),
      );
    }
    notifyListeners();
  }

  void toggleSelectAll(bool selected) {
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(selected: selected);
    }
    notifyListeners();
  }

  void toggleItem(int index, bool selected) {
    if (index < 0 || index >= _items.length) return;
    _items[index] = _items[index].copyWith(selected: selected);
    notifyListeners();
  }

  void incrementQuantity(int index) {
    if (index < 0 || index >= _items.length) return;
    final current = _items[index];
    if (current.quantity >= maxQuantityPerItem) return;
    _items[index] = current.copyWith(quantity: current.quantity + 1);
    notifyListeners();
  }

  void decrementQuantity(int index) {
    if (index < 0 || index >= _items.length) return;
    final current = _items[index];
    if (current.quantity <= 1) return;
    _items[index] = current.copyWith(quantity: current.quantity - 1);
    notifyListeners();
  }

  void removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }

  /// Removes checked-out items and returns the number of items ordered.
  int checkoutSelected() {
    final checkedOutCount = _items.where((item) => item.selected).length;
    if (checkedOutCount == 0) return 0;
    _items.removeWhere((item) => item.selected);
    notifyListeners();
    return checkedOutCount;
  }

  @visibleForTesting
  void resetToDefaults() {
    _items
      ..clear()
      ..addAll(_defaultItems);
    notifyListeners();
  }
}
