import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'database_helper.dart';
import 'product_model.dart';
import 'utils/price_formatter.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  static const Color _primaryColor = Color(0xFF2D2D2D);
  static const int _maxImages = 10;
  static const int _maxTitleLength = 100;
  static const int _maxDescriptionLength = 1000;
  static const int _maxCustomSizeLength = 12;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _categories = ['Tops', 'Outwear', 'Pants', 'Shoes'];
  String? _selectedCategory;

  // ─── SIZE SELECTION ──────────────────────────────────────────────
  final Set<String> _selectedSizes = {};
  final TextEditingController _customSizeController = TextEditingController();

  /// Predefined sizes per category.
  static const Map<String, List<String>> _categorySizes = {
    'Tops': ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
    'Outwear': ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
    'Pants': [
      'XS',
      'S',
      'M',
      'L',
      'XL',
      'XXL',
      '27',
      '28',
      '29',
      '30',
      '31',
      '32',
      '33',
      '34',
    ],
    'Shoes': ['36', '37', '38', '39', '40', '41', '42', '43', '44', '45'],
  };

  /// Extra custom sizes the user adds (only for the current session).
  final List<String> _customSizes = [];

  /// Combined list: predefined + custom.
  List<String> get _availableSizes {
    final predefined = _categorySizes[_selectedCategory] ?? [];
    return [...predefined, ..._customSizes];
  }

  final List<File> _imageFiles = [];
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage() async {
    if (_imageFiles.length >= _maxImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum $_maxImages images per product.'),
        ),
      );
      return;
    }

    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null || !mounted) return;

      final file = File(pickedFile.path);
      if (!await file.exists()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected image file is unavailable.')),
        );
        return;
      }

      setState(() {
        _imageFiles.add(file);
      });
    } on PlatformException catch (e) {
      debugPrint('Image picker permission/platform error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to access gallery. Check app permissions.'),
        ),
      );
    } catch (e) {
      debugPrint('Failed to pick image: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to select image.')),
      );
    }
  }

  Future<void> _uploadProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one image for the product.'),
        ),
      );
      return;
    }

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category.')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    final List<String> savedPaths = [];
    try {
      // 1. Copy all images to app-local storage
      final imagesDir = await DatabaseHelper.instance
          .getProductImagesDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      for (int i = 0; i < _imageFiles.length; i++) {
        final String fileName = '${timestamp}_$i.jpg';
        final String localPath = p.join(imagesDir.path, fileName);
        await _imageFiles[i].copy(localPath);
        savedPaths.add(localPath);
      }

      // 2. Save Product Data to SQLite (images joined as comma-separated)
      final parsedPrice = PriceFormatter.parsePrice(_priceController.text);
      final product = Product(
        title: _titleController.text.trim(),
        price: PriceFormatter.formatRupiah(parsedPrice),
        description: _descriptionController.text.trim(),
        category: _selectedCategory!,
        imagePath: savedPaths.join(','),
        sizes: _selectedSizes.join(','),
      );

      await DatabaseHelper.instance.insertProduct(product);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added successfully!')),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('Failed to save product: $e');
      // Clean up any files copied before the failure to avoid orphan files.
      for (final path in savedPaths) {
        try {
          final file = File(path);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (cleanupError) {
          debugPrint('Failed to clean up temporary image: $cleanupError');
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save product. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _customSizeController.dispose();
    super.dispose();
  }

  /// Shared input border helper
  InputDecoration _inputDecoration({String? hintText, Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.grey.shade400),
      prefixIcon: prefixIcon,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // ─── STICKY HEADER (matches cart_page / search_page) ───
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 27.0,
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
                      Expanded(
                        child: Text(
                          'Add New Product',
                          style: GoogleFonts.inriaSerif(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: _primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── SCROLLABLE CONTENT ─────────────────────────────
                Expanded(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(overscroll: false),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.all(20.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // --- MULTI IMAGE UPLOAD ---
                            const Text(
                              'Product Images',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'First image will be the main product image',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildImageGrid(),
                            const SizedBox(height: 24),

                            // --- TITLE FIELD (no placeholder example) ---
                            const Text(
                              'Product Title',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _titleController,
                              maxLength: _maxTitleLength,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter a product title';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // --- PRICE FIELD (permanent Rp prefix, dot separator) ---
                            const Text(
                              'Price',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                ThousandSeparatorInputFormatter(),
                              ],
                              decoration:
                                  _inputDecoration(
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.only(
                                        left: 16,
                                        right: 4,
                                      ),
                                      child: Text(
                                        'Rp',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: _primaryColor,
                                        ),
                                      ),
                                    ),
                                  ).copyWith(
                                    prefixIconConstraints: const BoxConstraints(
                                      minWidth: 0,
                                      minHeight: 0,
                                    ),
                                  ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter the price';
                                }
                                if (PriceFormatter.parsePrice(value) <= 0) {
                                  return 'Price must be greater than 0';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // --- CATEGORY DROPDOWN (themed colors) ---
                            const Text(
                              'Category',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedCategory,
                              hint: Text(
                                'Select Category',
                                style: TextStyle(color: Colors.grey.shade400),
                              ),
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: _primaryColor,
                              ),
                              dropdownColor: Colors.white,
                              style: const TextStyle(
                                fontSize: 15,
                                color: _primaryColor,
                              ),
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: _primaryColor,
                                  ),
                                ),
                              ),
                              items: _categories.map((String category) {
                                return DropdownMenuItem<String>(
                                  value: category,
                                  child: Text(
                                    category,
                                    style: const TextStyle(
                                      color: _primaryColor,
                                    ),
                                  ),
                                );
                              }).toList(),
                              selectedItemBuilder: (BuildContext context) {
                                return _categories.map((String category) {
                                  return Text(
                                    category,
                                    style: const TextStyle(
                                      color: _primaryColor,
                                      fontSize: 15,
                                    ),
                                  );
                                }).toList();
                              },
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedCategory = newValue;
                                  // Reset sizes when category changes
                                  _selectedSizes.clear();
                                  _customSizes.clear();
                                });
                              },
                              validator: (value) => value == null
                                  ? 'Please select a category'
                                  : null,
                            ),
                            const SizedBox(height: 20),

                            // --- SIZES FIELD (appears after category is selected) ---
                            if (_selectedCategory != null) ...[
                              const Text(
                                'Available Sizes',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _primaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Select all sizes available for this product',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildSizeSelector(),
                              const SizedBox(height: 20),
                            ],

                            // --- DESCRIPTION FIELD (no placeholder example) ---
                            const Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 4,
                              maxLength: _maxDescriptionLength,
                              decoration: _inputDecoration(),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter a description';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 40),

                            // --- SUBMIT BUTTON ---
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: _isUploading ? null : _uploadProduct,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  _isUploading
                                      ? 'Publishing...'
                                      : 'Publish Product',
                                  style: GoogleFonts.inriaSerif(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // --- LOADING OVERLAY ---
            if (_isUploading)
              Container(
                color: Colors.white.withValues(alpha: 0.7),
                child: const Center(
                  child: CircularProgressIndicator(color: _primaryColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── SIZE SELECTOR ───────────────────────────────────────────────

  Widget _buildSizeSelector() {
    final sizes = _availableSizes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Size chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: sizes.map((size) {
            final selected = _selectedSizes.contains(size);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (selected) {
                    _selectedSizes.remove(size);
                  } else {
                    _selectedSizes.add(size);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected ? _primaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? _primaryColor : Colors.grey.shade300,
                    width: 1.2,
                  ),
                ),
                child: Text(
                  size,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _primaryColor,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        // Add custom size row
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 42,
                child: TextField(
                  controller: _customSizeController,
                  maxLength: _maxCustomSizeLength,
                  inputFormatters: [
                    // Prevent commas because sizes are persisted comma-delimited.
                    FilteringTextInputFormatter.deny(RegExp(r'[,]')),
                  ],
                  style: const TextStyle(fontSize: 14, color: _primaryColor),
                  cursorColor: _primaryColor,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: _selectedCategory == 'Shoes'
                        ? 'e.g. 46'
                        : 'e.g. 3XL',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _primaryColor),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 42,
              child: ElevatedButton(
                onPressed: () {
                  final value = _customSizeController.text
                      .trim()
                      .replaceAll(',', '');
                  if (value.isEmpty) return;

                  final existingMatch = _availableSizes.cast<String?>().firstWhere(
                    (s) => s!.toLowerCase() == value.toLowerCase(),
                    orElse: () => null,
                  );

                  setState(() {
                    if (existingMatch != null) {
                      _selectedSizes.add(existingMatch);
                    } else {
                      _customSizes.add(value);
                      _selectedSizes.add(value);
                    }
                  });
                  _customSizeController.clear();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18),
                    SizedBox(width: 4),
                    Text(
                      'Add',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── MULTI IMAGE GRID ─────────────────────────────────────────────

  Widget _buildImageGrid() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        // Existing images
        ...List.generate(_imageFiles.length, (index) {
          return SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _imageFiles[index],
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 100,
                      height: 100,
                      color: Colors.grey.shade100,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
                // "Main" badge for first image
                if (index == 0)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(12),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: const Text(
                        'Main',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                // Delete button
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _imageFiles.removeAt(index);
                      });
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        // Add button
        if (_imageFiles.length < _maxImages)
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 28,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
