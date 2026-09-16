import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'bottom_nav.dart';
import 'cart_page.dart';
import 'widgets/product_image.dart';

class NotifPage extends StatefulWidget {
  const NotifPage({super.key});

  @override
  State<NotifPage> createState() => _NotifPageState();
}

class _NotifPageState extends State<NotifPage> {
  static const Color _primaryColor = Color(0xFF2D2D2D);

  // Sample order status data
  final List<Map<String, String>> _orderStatusItems = [
    {
      'title': 'Your order has arrived',
      'subtitle': 'Place an order and earn up to 80 XP',
      'date': '29 Mar 2026  16:09',
      'image':
          'https://images.unsplash.com/photo-1714143136385-c449be6760f6?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fGplYW5zfGVufDB8MnwwfHx8MA%3D%3D',
    },
    {
      'title': 'Your order is on its way',
      'subtitle': 'Get ready to take order.',
      'date': '10 Mar 2026  09:21',
      'image':
          'https://images.unsplash.com/photo-1714143136385-c449be6760f6?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fGplYW5zfGVufDB8MnwwfHx8MA%3D%3D',
    },
    {
      'title': 'Your order has arrived',
      'subtitle': 'Place an order and earn up to 80 XP',
      'date': '8 Mar 2026  10:10',
      'image':
          'https://images.unsplash.com/photo-1570612101900-0cbd96d73d40?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c25pa2Vyc3xlbnwwfHwwfHx8MA%3D%3D',
    },
    {
      'title': 'Your order is on its way',
      'subtitle': 'Get ready to take order.',
      'date': '18 Feb 2026  11:30',
      'image':
          'https://images.unsplash.com/photo-1570612101900-0cbd96d73d40?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c25pa2Vyc3xlbnwwfHwwfHx8MA%3D%3D',
    },
  ];

  // Track read/unread state for each order status item
  late final List<bool> _isRead = List.filled(_orderStatusItems.length, false);

  int get _unreadCount => _isRead.where((read) => !read).length;

  void _markAllAsRead() {
    if (_unreadCount == 0) return;
    setState(() {
      for (int i = 0; i < _isRead.length; i++) {
        _isRead[i] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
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
                  // Title
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                  // Cart icon (same as main page)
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
                        _primaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── SCROLLABLE CONTENT ─────────────────────────────────
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(overscroll: false),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ─── PROMOTIONS CARD ──────────────────────
                        _buildNotifCard(
                          icon: Icons.local_offer_outlined,
                          iconBgColor: const Color(0xFFF5F0EB),
                          title: 'Promotions',
                          subtitle:
                              'Only at Bekku can you get discounts of up to 30%...',
                          badgeCount: 6,
                        ),
                        const SizedBox(height: 12),

                        // ─── BEKKU INFO CARD ─────────────────────
                        _buildNotifCard(
                          icon: Icons.info_outline_rounded,
                          iconBgColor: const Color(0xFFF5F0EB),
                          title: 'Bekku Info',
                          subtitle:
                              'Please complete your personal information to yo...',
                          badgeCount: 2,
                        ),
                        const SizedBox(height: 28),

                        // ─── ORDER STATUS HEADER ─────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Order Status',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: _primaryColor,
                              ),
                            ),
                            GestureDetector(
                              onTap: _markAllAsRead,
                              child: Text(
                                'Mark As Read ($_unreadCount)',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _unreadCount > 0
                                      ? _primaryColor
                                      : Colors.grey.shade500,
                                  fontWeight: _unreadCount > 0
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // ─── ORDER STATUS LIST ───────────────────
                        ...List.generate(_orderStatusItems.length, (index) {
                          final item = _orderStatusItems[index];
                          return _buildOrderStatusItem(
                            title: item['title']!,
                            subtitle: item['subtitle']!,
                            date: item['date']!,
                            imageUrl: item['image']!,
                            isLast: index == _orderStatusItems.length - 1,
                            isRead: _isRead[index],
                            onTap: () {
                              setState(() {
                                _isRead[index] = true;
                              });
                            },
                          );
                        }),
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

      // ─── BOTTOM NAVIGATION BAR ──────────────────────────────────
      bottomNavigationBar: const BekkuBottomNav(currentIndex: 2),
    );
  }

  // ─── NOTIFICATION CARD (Promotions / Bekku Info) ──────────────────────────

  Widget _buildNotifCard({
    required IconData icon,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required int badgeCount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Icon container
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Icon(icon, size: 22, color: _primaryColor),
          ),
          const SizedBox(width: 12),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primaryColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Badge count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E0D8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$badgeCount',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Chevron
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey.shade500,
            size: 22,
          ),
        ],
      ),
    );
  }

  // ─── ORDER STATUS ITEM ────────────────────────────────────────────────────

  Widget _buildOrderStatusItem({
    required String title,
    required String subtitle,
    required String date,
    required String imageUrl,
    required bool isLast,
    required bool isRead,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product image with unread indicator
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ProductImage(
                      imagePath: imageUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      placeholderIconSize: 22,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    if (!isRead)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF2D2D2D),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _primaryColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!isLast)
            Divider(color: Colors.grey.shade200, thickness: 0.8, height: 20),
        ],
      ),
    );
  }
}
