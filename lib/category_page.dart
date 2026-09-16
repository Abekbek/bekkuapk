import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'database_helper.dart';
import 'product_detail_page.dart';
import 'product_model.dart';
import 'utils/price_formatter.dart';
import 'widgets/product_card.dart';

class CategoryPage extends StatefulWidget {
  final String categoryName;

  const CategoryPage({super.key, required this.categoryName});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  static const Color _primaryColor = Color(0xFF2D2D2D);
  static const double _maxPriceLimit = 1000000;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedSort = 'Newest';
  final Set<String> _selectedSizes = {};
  double _minPrice = 0;
  double _maxPrice = _maxPriceLimit;

  List<Product> _products = [];
  bool _isLoading = true;

  static const List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  static const List<String> _shoesSizes = [
    '36',
    '37',
    '38',
    '39',
    '40',
    '41',
    '42',
    '43',
    '44',
    '45',
  ];

  static const List<String> _sortOptions = [
    'Newest',
    'Most Popular',
    'Lowest Price',
    'Highest Price',
  ];

  List<Product> get _filteredProducts {
    var products = List<Product>.from(_products);

    // Search filter
    if (_searchQuery.isNotEmpty) {
      products = products
          .where((p) => p.title.toLowerCase().contains(_searchQuery))
          .toList();
    }

    // Size filter
    if (_selectedSizes.isNotEmpty) {
      final selectedLower = _selectedSizes.map((s) => s.toLowerCase()).toSet();
      products = products
          .where(
            (p) => p.sizeList.any(
              (size) => selectedLower.contains(size.toLowerCase()),
            ),
          )
          .toList();
    }

    // Price range filter
    if (_minPrice > 0 || _maxPrice < _maxPriceLimit) {
      final minInt = _minPrice.round();
      final maxInt = _maxPrice.round();
      products = products.where((p) {
        final price = PriceFormatter.parsePrice(p.price);
        if (price < minInt) return false;
        if (_maxPrice < _maxPriceLimit && price > maxInt) return false;
        return true;
      }).toList();
    }

    // Sort
    switch (_selectedSort) {
      case 'Lowest Price':
        products.sort(
          (a, b) => PriceFormatter.parsePrice(
            a.price,
          ).compareTo(PriceFormatter.parsePrice(b.price)),
        );
        break;
      case 'Highest Price':
        products.sort(
          (a, b) => PriceFormatter.parsePrice(
            b.price,
          ).compareTo(PriceFormatter.parsePrice(a.price)),
        );
        break;
      // Newest and Most Popular keep original order (already sorted by createdAt DESC)
    }

    return products;
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    DatabaseHelper.instance.productsVersion.addListener(_onProductsChanged);
    _loadProducts();
  }

  void _onProductsChanged() {
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await DatabaseHelper.instance.getProductsByCategory(
        widget.categoryName,
      );
      if (mounted) {
        setState(() {
          _products = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Failed to load category products: $e');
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

  // ─── FILTER BOTTOM SHEET ─────────────────────────────────────────
  void _showFilterSheet() {
    // Temporary state for the sheet
    final tempSizes = Set<String>.from(_selectedSizes);
    double tempMin = _minPrice;
    double tempMax = _maxPrice;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final sizeOptions = widget.categoryName == 'Shoes'
                ? _shoesSizes
                : _sizes;

            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  Text(
                    'Filter',
                    style: GoogleFonts.inriaSerif(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Size
                  const Text(
                    'Size',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: sizeOptions.map((size) {
                      final selected = tempSizes.contains(size);
                      return GestureDetector(
                        onTap: () {
                          setSheetState(() {
                            if (selected) {
                              tempSizes.remove(size);
                            } else {
                              tempSizes.add(size);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? _primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? _primaryColor
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Text(
                            size,
                            style: TextStyle(
                              fontSize: 13,
                              color: selected ? Colors.white : _primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Price Range
                  const Text(
                    'Price Range',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        PriceFormatter.formatRupiah(tempMin.round()),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        tempMax >= _maxPriceLimit
                            ? '${PriceFormatter.formatRupiah(_maxPriceLimit.round())}+'
                            : PriceFormatter.formatRupiah(tempMax.round()),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: RangeValues(tempMin, tempMax),
                    min: 0,
                    max: _maxPriceLimit,
                    divisions: 20,
                    activeColor: _primaryColor,
                    inactiveColor: Colors.grey.shade300,
                    onChanged: (values) {
                      setSheetState(() {
                        tempMin = values.start;
                        tempMax = values.end;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              tempSizes.clear();
                              tempMin = 0;
                              tempMax = _maxPriceLimit;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primaryColor,
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'Reset',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _selectedSizes
                                ..clear()
                                ..addAll(tempSizes);
                              _minPrice = tempMin;
                              _maxPrice = tempMax;
                            });
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'Apply',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─── SORT BOTTOM SHEET ───────────────────────────────────────────
  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Sort By',
                style: GoogleFonts.inriaSerif(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _primaryColor,
                ),
              ),
              const SizedBox(height: 12),

              ..._sortOptions.map((option) {
                final selected = _selectedSort == option;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedSort = option;
                    });
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 15,
                              color: _primaryColor,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_circle,
                            color: _primaryColor,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ─── STICKY HEADER ────────────────────────────────────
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
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.arrow_back,
                      color: _primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    widget.categoryName,
                    style: GoogleFonts.inriaSerif(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _primaryColor,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(
                          fontSize: 13,
                          color: _primaryColor,
                        ),
                        cursorColor: _primaryColor,
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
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
                                  size: 18,
                                  color: _primaryColor,
                                ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 0,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: _primaryColor,
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── SCROLLABLE CONTENT ───────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadProducts,
                color: _primaryColor,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(
                    context,
                  ).copyWith(overscroll: false),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ─── FILTER & SORT ROW ─────────────────────
                        Row(
                          children: [
                            // Filter button
                            Expanded(
                              child: GestureDetector(
                                onTap: _showFilterSheet,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _hasActiveFilters
                                          ? _primaryColor
                                          : Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(25),
                                    color: _hasActiveFilters
                                        ? _primaryColor.withValues(alpha: 0.05)
                                        : Colors.transparent,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.tune_rounded,
                                        size: 18,
                                        color: _hasActiveFilters
                                            ? _primaryColor
                                            : Colors.grey.shade600,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Filter',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: _hasActiveFilters
                                              ? _primaryColor
                                              : Colors.grey.shade700,
                                        ),
                                      ),
                                      if (_hasActiveFilters) ...[
                                        const SizedBox(width: 4),
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: _primaryColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Sort button
                            Expanded(
                              child: GestureDetector(
                                onTap: _showSortSheet,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _selectedSort != 'Newest'
                                          ? _primaryColor
                                          : Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(25),
                                    color: _selectedSort != 'Newest'
                                        ? _primaryColor.withValues(alpha: 0.05)
                                        : Colors.transparent,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.sort_rounded,
                                        size: 18,
                                        color: _selectedSort != 'Newest'
                                            ? _primaryColor
                                            : Colors.grey.shade600,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _selectedSort,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: _selectedSort != 'Newest'
                                              ? _primaryColor
                                              : Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // ─── RESULTS COUNT ─────────────────────────
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 60),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: _primaryColor,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            '${products.length} products found',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // ─── PRODUCT GRID ──────────────────────────
                          if (products.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 60),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      size: 48,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No products found',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Try adjusting your search or filters',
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
                              itemCount: products.length,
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
                                          category: widget.categoryName,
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
                        const SizedBox(height: 20),
                      ],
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

  bool get _hasActiveFilters =>
      _selectedSizes.isNotEmpty || _minPrice > 0 || _maxPrice < _maxPriceLimit;
}
