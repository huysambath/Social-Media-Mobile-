import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

/// Floating home navigation built with the salomon_bottom_bar package.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: const Color(0xFFE3EAF6)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A2563EB),
              blurRadius: 24,
              spreadRadius: -6,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: SalomonBottomBar(
          currentIndex: selectedIndex,
          onTap: onItemSelected,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          backgroundColor: Colors.transparent,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: const Color(0xFF64748B),
          selectedColorOpacity: 0,
          margin: EdgeInsets.zero,
          itemPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          items: [
            _navItem('Home', LucideIcons.home),
            _navItem('Friends', LucideIcons.users),
            _navItem('Course', LucideIcons.book),
            _navItem('Article', LucideIcons.newspaper),
            _navItem('Music', LucideIcons.music),
            _navItem('Profile', LucideIcons.user),
          ],
        ),
      ),
    );
  }

  SalomonBottomBarItem _navItem(String label, IconData icon) {
    return SalomonBottomBarItem(
      icon: Icon(icon),
      activeIcon: Icon(icon),
      title: Text(label),
    );
  }
}
