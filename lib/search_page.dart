import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'product_detail_page.dart';
import 'product_model.dart';
import 'widgets/product_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const Color _primaryColor = Color(0xFF2D2D2D);
  static const int _maxRecentSearches = 10;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _recentSearches = [];

  final List<String> _popularSearches = [
    'Hoodie',
    'Sneakers',
    'T-shirt',
    'Jacket',
  ];

  List<Product> _recommendedProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    DatabaseHelper.instance.productsVersion.addListener(_onProductsChanged);
    _loadRecommendedProducts();
  }

  void _onProductsChanged() {
    _loadRecommendedProducts();
  }

  Future<void> _loadRecommendedProducts() async {
    try {
      final products = await DatabaseHelper.instance.getProducts();
      if (mounted) {
        setState(() {
          _recommendedProducts = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Failed to load recommended products: $e');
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
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _suggestions {
    if (_searchQuery.isEmpty) return [];
    final allKeywords = <String>{
      ..._recentSearches,
      ..._popularSearches,
      ..._recommendedProducts.map((p) => p.title),
    };
    return allKeywords
        .where((k) => k.toLowerCase().contains(_searchQuery))
        .toList();
  }

  List<Product> get _displayedProducts {
    if (_searchQuery.isEmpty) {
      return _recommendedProducts;
    }
    return _recommendedProducts
        .where(
          (p) =>
              p.title.toLowerCase().contains(_searchQuery) ||
              p.category.toLowerCase().contains(_searchQuery),
        )
        .toList();
  }

  void _performSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _searchController.text = trimmed;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: trimmed.length),
    );
    setState(() {
      _recentSearches.remove(trimmed);
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > _maxRecentSearches) {
        _recentSearches.removeLast();
      }
    });
  }

  void _removeRecentSearch(int index) {
    setState(() {
      _recentSearches.removeAt(index);
    });
  }

  void _clearAllRecentSearches() {
    setState(() {
      _recentSearches.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // SEARCH HEADER
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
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
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(
                      padding: EdgeInsets.only(right: 12.0),
                      child: Icon(
                        Icons.arrow_back,
                        color: _primaryColor,
                        size: 24,
                      ),
                    ),
                  ),
                  // Search bar
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _performSearch,
                        style: const TextStyle(
                          fontSize: 14,
                          color: _primaryColor,
                        ),
                        cursorColor: _primaryColor,
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? GestureDetector(
                                  onTap: _searchController.clear,
                                  child: Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Colors.grey.shade600,
                                  ),
                                )
                              : const Icon(
                                  Icons.search,
                                  size: 20,
                                  color: _primaryColor,
                                ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 0,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: _primaryColor,
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SCROLLABLE CONTENT
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadRecommendedProducts,
                color: _primaryColor,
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
                          // SEARCH SUGGESTIONS (visible when typing)
                          if (_searchQuery.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildSuggestions(),
                          ],

                          // RECENT SEARCH (visible when not typing & list is non-empty)
                          if (_searchQuery.isEmpty &&
                              _recentSearches.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _buildRecentSearchSection(),
                          ],

                          // POPULAR SEARCHES (visible when not typing)
                          if (_searchQuery.isEmpty) ...[
                            const SizedBox(height: 24),
                            _buildPopularSearchesSection(),
                          ],

                          // SEARCH RESULTS / RECOMMENDED FOR YOU
                          const SizedBox(height: 28),
                          _buildRecommendedSection(),
                          const SizedBox(height: 20),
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
    );
  }

  // ─── SEARCH SUGGESTIONS ───────────────────────────────────────────────────

  Widget _buildSuggestions() {
    final suggestions = _suggestions;
    if (suggestions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: Center(
          child: Text(
            'No matching suggestions',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ),
      );
    }
    return Column(
      children: suggestions.map((s) {
        return InkWell(
          onTap: () => _performSearch(s),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 12.0,
              horizontal: 4.0,
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    s,
                    style: const TextStyle(fontSize: 14, color: _primaryColor),
                  ),
                ),
                Icon(
                  Icons.north_west_rounded,
                  color: Colors.grey.shade400,
                  size: 16,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── RECENT SEARCH SECTION ────────────────────────────────────────────────

  Widget _buildRecentSearchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent search',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            GestureDetector(
              onTap: _clearAllRecentSearches,
              child: Text(
                'Clear all',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Recent search items
        ...List.generate(_recentSearches.length, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: InkWell(
              onTap: () => _performSearch(_recentSearches[index]),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Icon(Icons.history, color: Colors.grey.shade500, size: 22),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        _recentSearches[index],
                        style: const TextStyle(
                          fontSize: 14,
                          color: _primaryColor,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _removeRecentSearch(index),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.close,
                          color: Colors.grey.shade500,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ─── POPULAR SEARCHES SECTION ─────────────────────────────────────────────

  Widget _buildPopularSearchesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Searches',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryColor,
          ),
        ),
        const SizedBox(height: 14),
        // Two-column layout
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column
            Expanded(
              child: Column(
                children: _popularSearches
                    .asMap()
                    .entries
                    .where((e) => e.key.isEven)
                    .map((e) => _buildPopularItem(e.value))
                    .toList(),
              ),
            ),
            // Right column
            Expanded(
              child: Column(
                children: _popularSearches
                    .asMap()
                    .entries
                    .where((e) => e.key.isOdd)
                    .map((e) => _buildPopularItem(e.value))
                    .toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPopularItem(String keyword) {
    return InkWell(
      onTap: () => _performSearch(keyword),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            const Text('🔥', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                keyword,
                style: const TextStyle(fontSize: 14, color: _primaryColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── RECOMMENDED / MATCHING PRODUCTS SECTION ──────────────────────────────

  Widget _buildRecommendedSection() {
    final products = _displayedProducts;
    final sectionTitle = _searchQuery.isEmpty
        ? 'Recommended for You'
        : 'Search Results';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sectionTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryColor,
          ),
        ),
        const SizedBox(height: 14),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: CircularProgressIndicator(
                color: _primaryColor,
                strokeWidth: 2,
              ),
            ),
          )
        else if (products.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    _searchQuery.isEmpty
                        ? Icons.inventory_2_outlined
                        : Icons.search_off_rounded,
                    size: 40,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _searchQuery.isEmpty
                        ? 'No products yet'
                        : 'No matching products found',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            itemCount: products.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.75,
            ),
            itemBuilder: (context, index) {
              final p = products[index];
              return ProductCard(
                title: p.title,
                price: p.price,
                imagePath: p.primaryImage,
                showShadow: true,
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
                        additionalImages: p.imageList.length > 1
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
    );
  }
}
