import 'package:bekkuapk/cart_page.dart';
import 'package:bekkuapk/notif_page.dart';
import 'package:bekkuapk/product_detail_page.dart';
import 'package:bekkuapk/product_model.dart';
import 'package:bekkuapk/services/cart_service.dart';
import 'package:bekkuapk/utils/price_formatter.dart';
import 'package:bekkuapk/widgets/product_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PriceFormatter', () {
    test('formats Rupiah and thousands accurately', () {
      expect(PriceFormatter.formatThousands(0), '0');
      expect(PriceFormatter.formatThousands(1500), '1.500');
      expect(PriceFormatter.formatThousands(1500000), '1.500.000');
      expect(PriceFormatter.formatRupiah(200999), 'Rp200.999');
      expect(PriceFormatter.formatRupiah(-5000), '-Rp5.000');
    });

    test('parses formatted prices safely', () {
      expect(PriceFormatter.parsePrice('Rp200.999'), 200999);
      expect(PriceFormatter.parsePrice(''), 0);
      expect(PriceFormatter.parsePrice('abc'), 0);
    });

    test('ThousandSeparatorInputFormatter caps digits and formats', () {
      final formatter = ThousandSeparatorInputFormatter(maxDigits: 6);
      const oldValue = TextEditingValue.empty;

      final formatted = formatter.formatEditUpdate(
        oldValue,
        const TextEditingValue(text: '001234567'),
      );
      expect(formatted.text, '123.456');
    });
  });

  group('Product model', () {
    test('parses imageList, primaryImage, and sizeList cleanly', () {
      const product = Product(
        id: 1,
        title: 'Denim Jacket',
        price: 'Rp250.000',
        description: 'Classic jacket',
        category: 'Outwear',
        imagePath: ' /tmp/a.jpg , , /tmp/b.jpg ',
        sizes: ' M , L , XL ',
      );

      expect(product.imageList, ['/tmp/a.jpg', '/tmp/b.jpg']);
      expect(product.primaryImage, '/tmp/a.jpg');
      expect(product.sizeList, ['M', 'L', 'XL']);
    });

    test('handles empty and malformed map safely', () {
      final product = Product.fromMap({
        'id': '42',
        'title': null,
        'price': 100000,
      });

      expect(product.id, 42);
      expect(product.title, '');
      expect(product.price, '100000');
      expect(product.primaryImage, '');
      expect(product.imageList, isEmpty);
      expect(product.sizeList, isEmpty);
    });
  });

  group('ProductImage URL validation', () {
    test('allows only valid https URLs', () {
      expect(
        ProductImage.isValidHttpsUrl('https://images.unsplash.com/photo-1'),
        isTrue,
      );
      expect(
        ProductImage.isValidHttpsUrl('http://images.unsplash.com/photo-1'),
        isFalse,
      );
      expect(ProductImage.isValidHttpsUrl('https://'), isFalse);
      expect(ProductImage.isValidHttpsUrl('/data/user/0/image.jpg'), isFalse);
      expect(ProductImage.isValidHttpsUrl(''), isFalse);
    });
  });

  group('CartService', () {
    setUp(() {
      CartService.instance.resetToDefaults();
    });

    test('adds items, merges duplicates, and computes totals', () {
      final cart = CartService.instance;
      final initialCount = cart.items.length;

      cart.addItem(
        name: 'Test Tee',
        price: 100000,
        imagePath: '',
        size: 'M',
      );
      expect(cart.items.length, initialCount + 1);
      expect(cart.items.first.quantity, 1);

      cart.addItem(
        name: 'Test Tee',
        price: 100000,
        imagePath: '',
        size: 'M',
      );
      expect(cart.items.length, initialCount + 1);
      expect(cart.items.first.quantity, 2);

      final checkedOut = cart.checkoutSelected();
      expect(checkedOut, greaterThan(0));
      expect(cart.hasSelectedItems, isFalse);
      expect(cart.deliveryFee, 0);
      expect(cart.total, 0);
    });
  });

  group('Widget smoke tests', () {
    setUp(() {
      CartService.instance.resetToDefaults();
    });

    testWidgets('CartPage renders items and updates summary on Select all', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: CartPage()));

      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('Order Summary'), findsOneWidget);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();

      expect(CartService.instance.allSelected, isTrue);
    });

    testWidgets('NotifPage marks all notifications as read', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: NotifPage()));

      expect(find.text('Mark As Read (4)'), findsOneWidget);
      await tester.tap(find.text('Mark As Read (4)'));
      await tester.pump();

      expect(find.text('Mark As Read (0)'), findsOneWidget);
    });

    testWidgets('ProductDetailPage renders custom sizes without overflow', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProductDetailPage(
            title: 'Running Shoes',
            price: 'Rp350.000',
            imageUrl: '',
            category: 'Shoes',
            description: 'Lightweight sneakers',
            sizes: ['38', '39', '40', '41', '42', '43', '44'],
          ),
        ),
      );

      expect(find.text('Running Shoes'), findsOneWidget);
      expect(find.text('44'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
