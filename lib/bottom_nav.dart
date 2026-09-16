import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'messages_page.dart';
import 'notif_page.dart';
import 'profile_page.dart';

class BekkuBottomNav extends StatelessWidget {
  const BekkuBottomNav({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  static const Color _primaryColor = Color(0xFF2D2D2D);

  static const List<String> _iconPaths = [
    'assets/home.svg',
    'assets/message.svg',
    'assets/notif.svg',
    'assets/profile.svg',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── INDICATOR LINE ROW ─────────────────────────────
            Row(
              children: List.generate(4, (index) {
                return Expanded(
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 3,
                      width: index == currentIndex ? 30 : 0,
                      decoration: BoxDecoration(
                        color: index == currentIndex
                            ? _primaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                );
              }),
            ),
            // ─── ICON ROW ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(4, (index) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _onTap(context, index),
                    child: SizedBox(
                      width: 50,
                      height: 36,
                      child: Center(
                        child: SvgPicture.asset(
                          _iconPaths[index],
                          height: 26,
                          width: 26,
                          colorFilter: const ColorFilter.mode(
                            _primaryColor,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;

    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 1) {
      if (currentIndex == 0) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MessagesPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MessagesPage()),
        );
      }
    } else if (index == 2) {
      if (currentIndex == 0) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NotifPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const NotifPage()),
        );
      }
    } else if (index == 3) {
      if (currentIndex == 0) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfilePage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfilePage()),
        );
      }
    }
  }
}
