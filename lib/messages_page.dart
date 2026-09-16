import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'cart_page.dart';
import 'bottom_nav.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  static const Color _primaryColor = Color(0xFF2D2D2D);

  // Sample message data
  static const List<Map<String, String>> _messages = [
    {
      'name': 'Bekku CS',
      'message': 'Hello, my name is CS Abek. I see that you haven\'t added a...',
      'time': 'Today, 19:01',
      'icon': 'assets/messages/bekku_cs.svg',
    },
    {
      'name': 'Customer Service',
      'message': 'Custom message',
      'time': 'Yesterday, 20:01',
      'icon': 'assets/messages/cos_ser.svg',
    },
    {
      'name': 'Chat Bekku',
      'message': 'Custom message',
      'time': 'Saturday, 08:51',
      'icon': 'assets/messages/bekku_chat.svg',
    },
    {
      'name': 'Help Center',
      'message': 'Custom message',
      'time': 'Friday, 03:01',
      'icon': 'assets/messages/help_center.svg',
    },
  ];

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
                      'Messages',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                  // Cart icon (same as other pages)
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
                        // ─── MESSAGE LIST ──────────────────────────
                        ...List.generate(_messages.length, (index) {
                          final msg = _messages[index];
                          return _buildMessageItem(
                            name: msg['name']!,
                            message: msg['message']!,
                            time: msg['time']!,
                            iconPath: msg['icon']!,
                            isLast: index == _messages.length - 1,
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
      bottomNavigationBar: const BekkuBottomNav(currentIndex: 1),
    );
  }

  // ─── MESSAGE ITEM ──────────────────────────────────────────────────────────

  Widget _buildMessageItem({
    required String name,
    required String message,
    required String time,
    required String iconPath,
    required bool isLast,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar icon (SVG in a rounded container)
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0EB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SvgPicture.asset(
                    iconPath,
                    fit: BoxFit.cover,
                    width: 50,
                    height: 50,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time,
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
    );
  }
}
