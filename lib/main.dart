import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bottom_nav.dart';
import 'cart_page.dart';
import 'category_page.dart';
import 'database_helper.dart';
import 'product_detail_page.dart';
import 'product_model.dart';
import 'search_page.dart';
import 'widgets/product_card.dart';
import 'widgets/product_image.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const BekkuApp());
}

class BekkuApp extends StatelessWidget {
  const BekkuApp({super.key});

  static const Color mainTextColor = Color(0xFF2D2D2D);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bekku',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.inriaSerifTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: mainTextColor, displayColor: mainTextColor),
      ),
      home: const BekkuHomePage(),
    );
  }
}

class BekkuHomePage extends StatefulWidget {
  const BekkuHomePage({super.key});

  @override
  State<BekkuHomePage> createState() => _BekkuHomePageState();
}

class _BekkuHomePageState extends State<BekkuHomePage> {
  static const Color _iconColor = Color(0xFF2D2D2D);

  static const List<String> _bannerImages = [
    'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?q=80&w=800',
    'https://images.unsplash.com/photo-1445205170230-053b83016050?q=80&w=800',
    'https://images.unsplash.com/photo-1483985988355-763728e1935b?q=80&w=800',
    'https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?q=80&w=800',
  ];

  late final PageController _pageController;
  late final Timer _autoScrollTimer;
  int _currentPage = 0;

  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 10000);
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_pageController.hasClients) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
    DatabaseHelper.instance.productsVersion.addListener(_onProductsChanged);
    _loadProducts();
  }

  void _onProductsChanged() {
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await DatabaseHelper.instance.getProducts();
      if (mounted) {
        setState(() {
          _products = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Failed to load products: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    DatabaseHelper.instance.productsVersion.removeListener(_onProductsChanged);
    _autoScrollTimer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _openCategory(String categoryName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryPage(categoryName: categoryName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // STICKY HEADER
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 20.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // LOGO BEKKU (SVG)
                  SvgPicture.asset(
                    'assets/bekku.svg',
                    height: 33,
                    colorFilter: const ColorFilter.mode(
                      _iconColor,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 15),
                  // SEARCH BAR (tap to open Search Page)
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SearchPage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Search',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.search,
                              size: 20,
                              color: _iconColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  // SHOPPING CART ICON
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartPage(),
                        ),
                      );
                    },
                    child: SvgPicture.asset(
                      'assets/cart.svg',
                      height: 26,
                      width: 26,
                      colorFilter: const ColorFilter.mode(
                        _iconColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SCROLLABLE CONTENT
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadProducts,
                color: _iconColor,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(
                    context,
                  ).copyWith(overscroll: false),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 10.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),

                          // BANNER PROMO CAROUSEL
                          SizedBox(
                            height: 150,
                            child: PageView.builder(
                              controller: _pageController,
                              onPageChanged: (index) {
                                setState(
                                  () =>
                                      _currentPage = index % _bannerImages.length,
                                );
                              },
                              itemBuilder: (context, index) {
                                final bannerIndex = index % _bannerImages.length;
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: Colors.brown.shade100,
                                  ),
                                  child: ProductImage(
                                    imagePath: _bannerImages[bannerIndex],
                                    width: double.infinity,
                                    height: 150,
                                    fit: BoxFit.cover,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          // CAROUSEL DOTS
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _bannerImages.length,
                              (index) => Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: _currentPage == index
                                      ? _iconColor
                                      : Colors.transparent,
                                  border: _currentPage == index
                                      ? null
                                      : Border.all(color: Colors.grey),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // KATEGORI (Menu)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(15),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade100,
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildCategoryIcon(
                                  'assets/tops.svg',
                                  'Tops',
                                  () => _openCategory('Tops'),
                                ),
                                _buildCategoryIcon(
                                  'assets/outwear.svg',
                                  'Outwear',
                                  () => _openCategory('Outwear'),
                                ),
                                _buildCategoryIcon(
                                  'assets/pants.svg',
                                  'Pants',
                                  () => _openCategory('Pants'),
                                ),
                                _buildCategoryIcon(
                                  'assets/shoes.svg',
                                  'Shoes',
                                  () => _openCategory('Shoes'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),

                          // NEW PRODUCTS TITLE
                          const Text(
                            'New Products',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _iconColor,
                            ),
                          ),
                          const SizedBox(height: 15),

                          // PRODUCT GRID (from SQLite)
                          if (_isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 60),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: _iconColor,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          else if (_products.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 60),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 48,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No products yet',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Add products from your profile page',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            GridView.builder(
                              itemCount: _products.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 15,
                                    mainAxisSpacing: 15,
                                    childAspectRatio: 0.75,
                                  ),
                              itemBuilder: (context, index) {
                                final p = _products[index];
                                return ProductCard(
                                  title: p.title,
                                  price: p.price,
                                  imagePath: p.primaryImage,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ProductDetailPage(
                                          title: p.title,
                                          price: p.price,
                                          imageUrl: p.primaryImage,
                                          category: p.category,
                                          description: p.description,
                                          sizes: p.sizeList,
                                          additionalImages:
                                              p.imageList.length > 1
                                              ? p.imageList.sublist(1)
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: const BekkuBottomNav(currentIndex: 0),
    );
  }

  // Widget bantuan untuk Kategori
  Widget _buildCategoryIcon(String svgPath, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          SvgPicture.asset(
            svgPath,
            height: 22,
            width: 22,
            colorFilter: const ColorFilter.mode(_iconColor, BlendMode.srcIn),
          ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 12, color: _iconColor)),
        ],
      ),
    );
  }
}
