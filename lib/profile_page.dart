import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'add_product_page.dart';
import 'bottom_nav.dart';
import 'widgets/product_image.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color _primaryColor = Color(0xFF2D2D2D);
  static const String _avatarUrl = 'https://i.pravatar.cc/100';

  void _showFeatureNotice(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is not available yet.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Sign Out',
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: _primaryColor),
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
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signed out.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 20.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // ─── PROFILE CARD ──────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade100,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Top row: avatar + name/email
                        Row(
                          children: [
                            // Avatar with camera badge
                            Stack(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey.shade200,
                                  ),
                                  child: ClipOval(
                                    child: ProductImage(
                                      imagePath: _avatarUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      placeholderIconSize: 26,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    child: SvgPicture.asset(
                                      'assets/profile/profile_camera.svg',
                                      height: 14,
                                      width: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            // Name & email
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Flexible(
                                        child: Text(
                                          'Abek Nurmagomedov',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: _primaryColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      SvgPicture.asset(
                                        'assets/profile/name_edit.svg',
                                        height: 14,
                                        width: 14,
                                        colorFilter: const ColorFilter.mode(
                                          _primaryColor,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'h*****0@gmail.com',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Divider(color: Colors.grey.shade200, height: 1),
                        const SizedBox(height: 14),

                        // Bottom section: balance + gold member / top up + vouchers
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left side: balance + top up
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Balance row
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        'assets/profile/balance.svg',
                                        height: 18,
                                        width: 18,
                                        colorFilter: const ColorFilter.mode(
                                          _primaryColor,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Rp6.850.000',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: _primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Top Up button
                                  GestureDetector(
                                    onTap: () =>
                                        _showFeatureNotice(context, 'Top Up'),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.add,
                                            size: 16,
                                            color: Colors.grey.shade700,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Top Up',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Right side: gold member + vouchers
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Gold member
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/profile/gold_member.svg',
                                      height: 18,
                                      width: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    const SizedBox(
                                      width: 85,
                                      child: Text(
                                        'Gold member',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _primaryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 16,
                                      color: Colors.grey.shade400,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                // My Vouchers
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/profile/voucher.svg',
                                      height: 18,
                                      width: 18,
                                      colorFilter: const ColorFilter.mode(
                                        _primaryColor,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const SizedBox(
                                      width: 85,
                                      child: Text(
                                        'My Vouchers',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _primaryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 16,
                                      color: Colors.grey.shade400,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // ─── MY ORDERS SECTION ─────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Orders',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'View order history',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Order status icons row
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                        _buildOrderIcon('assets/profile/to_pay.svg', 'To Pay'),
                        _buildOrderIcon(
                          'assets/profile/to_ship.svg',
                          'To Ship',
                        ),
                        _buildOrderIcon(
                          'assets/profile/to_receive.svg',
                          'To Receive',
                        ),
                        _buildOrderIcon('assets/profile/reviews.svg', 'Review'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ─── MENU ITEMS ────────────────────────────────
                  _buildMenuItem(
                    context,
                    'assets/profile/wishlist.svg',
                    'Wishlist',
                    trailing: '12',
                  ),
                  _buildMenuItem(
                    context,
                    'assets/profile/my_reviews.svg',
                    'My Reviews',
                  ),
                  _buildMenuItem(
                    context,
                    'assets/profile/shipping_address.svg',
                    'Shipping Address',
                    useColorFilter: false,
                  ),
                  _buildMenuItem(
                    context,
                    'assets/profile/payment_methods.svg',
                    'Payment Methods',
                  ),
                  _buildMenuItem(
                    context,
                    'assets/profile/account_set.svg',
                    'Account Settings',
                  ),
                  const SizedBox(height: 30),

                  // ─── ADD PRODUCT BUTTON ──────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddProductPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_box_outlined, size: 20),
                      label: const Text(
                        'Add Product',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _primaryColor,
                        side: const BorderSide(color: _primaryColor, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ─── SIGN OUT BUTTON ───────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => _confirmSignOut(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ─── VERSION TEXT ──────────────────────────────
                  Center(
                    child: Text(
                      'Bekku Version 1.12 | Build With Intention',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: const BekkuBottomNav(currentIndex: 3),
    );
  }

  // ─── HELPER: Order Status Icon ──────────────────────────────────────────
  Widget _buildOrderIcon(String svgPath, String label) {
    return Column(
      children: [
        SvgPicture.asset(
          svgPath,
          height: 20,
          width: 20,
          colorFilter: const ColorFilter.mode(_primaryColor, BlendMode.srcIn),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: _primaryColor)),
      ],
    );
  }

  // ─── HELPER: Menu Item Row ──────────────────────────────────────────────
  Widget _buildMenuItem(
    BuildContext context,
    String svgPath,
    String title, {
    String? trailing,
    bool useColorFilter = true,
  }) {
    return InkWell(
      onTap: () => _showFeatureNotice(context, title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Center(
                child: SvgPicture.asset(
                  svgPath,
                  height: 20,
                  width: 20,
                  colorFilter: useColorFilter
                      ? const ColorFilter.mode(_primaryColor, BlendMode.srcIn)
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 15, color: _primaryColor),
              ),
            ),
            if (trailing != null) ...[
              Text(
                trailing,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right, size: 20, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
