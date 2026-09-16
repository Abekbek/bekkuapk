import 'package:flutter/material.dart';
import 'services/cart_service.dart';
import 'utils/price_formatter.dart';
import 'widgets/product_image.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color _primaryColor = Color(0xFF2D2D2D);
  final CartService _cartService = CartService.instance;

  Future<void> _confirmCheckout() async {
    final totalFormatted = PriceFormatter.formatRupiah(_cartService.total);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Confirm Checkout',
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Proceed with order total $totalFormatted?',
          style: const TextStyle(color: _primaryColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final count = _cartService.checkoutSelected();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order placed for $count item(s)!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _cartService,
          builder: (context, _) {
            final items = _cartService.items;

            return Column(
              children: [
                // ─── HEADER ──────────────────────────────────────────────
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
                      // Back button
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(
                          Icons.arrow_back,
                          color: _primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Title
                      const Expanded(
                        child: Text(
                          'Cart',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: _primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── SCROLLABLE CONTENT ─────────────────────────────────
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 52,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Your cart is empty',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(overscroll: false),
                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ─── SELECT ALL ─────────────────────────────
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                    vertical: 12.0,
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: Checkbox(
                                          value: _cartService.allSelected,
                                          onChanged: (val) =>
                                              _cartService.toggleSelectAll(
                                                val ?? false,
                                              ),
                                          activeColor: _primaryColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          side: BorderSide(
                                            color: Colors.grey.shade400,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        'Select all',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Divider(
                                  color: Colors.grey.shade200,
                                  thickness: 1,
                                  height: 1,
                                ),

                                // ─── CART ITEMS ─────────────────────────────
                                ...List.generate(items.length, (index) {
                                  final item = items[index];
                                  return _buildCartItem(
                                    index: index,
                                    item: item,
                                    isLast: index == items.length - 1,
                                  );
                                }),

                                const SizedBox(height: 12),

                                // ─── VOUCHER SECTION ────────────────────────
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'No vouchers available right now.',
                                          ),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF9F7F5),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.confirmation_number_outlined,
                                            color: _primaryColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          const Expanded(
                                            child: Text(
                                              'Use your Bekku voucher',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: _primaryColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            color: Colors.grey.shade500,
                                            size: 22,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // ─── ORDER SUMMARY ──────────────────────────
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Divider(
                                        color: Colors.grey.shade200,
                                        thickness: 1,
                                        height: 1,
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Order Summary',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: _primaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      _buildSummaryRow(
                                        'Subtotal:',
                                        PriceFormatter.formatRupiah(
                                          _cartService.subtotal,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _buildSummaryRow(
                                        'Delivery Fee:',
                                        PriceFormatter.formatRupiah(
                                          _cartService.deliveryFee,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _buildSummaryRow('Voucher Discount:', '-'),
                                      const SizedBox(height: 14),
                                      Divider(
                                        color: Colors.grey.shade200,
                                        thickness: 1,
                                        height: 1,
                                      ),
                                      const SizedBox(height: 14),
                                      // Total + Checkout
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Total:',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: _primaryColor,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                PriceFormatter.formatRupiah(
                                                  _cartService.total,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: _primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          // Checkout button
                                          ElevatedButton(
                                            onPressed:
                                                _cartService.hasSelectedItems
                                                ? _confirmCheckout
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _primaryColor,
                                              foregroundColor: Colors.white,
                                              disabledBackgroundColor:
                                                  Colors.grey.shade300,
                                              disabledForegroundColor:
                                                  Colors.grey.shade500,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 28,
                                                    vertical: 12,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              elevation: 0,
                                            ),
                                            child: const Text(
                                              'Checkout',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 30),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ─── CART ITEM WIDGET ──────────────────────────────────────────────────────

  Widget _buildCartItem({
    required int index,
    required CartItem item,
    required bool isLast,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Checkbox
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: item.selected,
                  onChanged: (value) =>
                      _cartService.toggleItem(index, value ?? false),
                  activeColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                ),
              ),
              const SizedBox(width: 12),
              // Product image (supports both HTTPS and local product images)
              ProductImage(
                imagePath: item.imagePath,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                placeholderIconSize: 22,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 12),
              // Product info + quantity controls
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _primaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.size.isNotEmpty
                          ? '${PriceFormatter.formatRupiah(item.price)} · Size ${item.size}'
                          : PriceFormatter.formatRupiah(item.price),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Quantity controls
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildQtyButton(
                      icon: Icons.remove,
                      onTap: () => _cartService.decrementQuantity(index),
                      enabled: item.quantity > 1,
                    ),
                    Container(
                      width: 28,
                      alignment: Alignment.center,
                      child: Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _primaryColor,
                        ),
                      ),
                    ),
                    _buildQtyButton(
                      icon: Icons.add,
                      onTap: () => _cartService.incrementQuantity(index),
                      enabled: item.quantity < CartService.maxQuantityPerItem,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => _cartService.removeItem(index),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Divider(
              color: Colors.grey.shade200,
              thickness: 0.8,
              height: 1,
            ),
          ),
      ],
    );
  }

  // ─── QUANTITY BUTTON ───────────────────────────────────────────────────────

  Widget _buildQtyButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: enabled ? _primaryColor : Colors.grey.shade300,
        ),
      ),
    );
  }

  // ─── SUMMARY ROW ──────────────────────────────────────────────────────────

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: _primaryColor,
          ),
        ),
      ],
    );
  }
}
