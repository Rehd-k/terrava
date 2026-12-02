import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:terrava/core/theme/terrava_theme.dart';

/// Shared floating pill nav for Home / Map / Saved / Messages / Profile.
class TerravaBottomNav extends StatelessWidget {
  const TerravaBottomNav({
    super.key,
    required this.activeIndex,
    required this.onTap,
    this.messagesBadge = 0,
    this.dark = false,
  });

  final int activeIndex;
  final ValueChanged<int> onTap;
  final int messagesBadge;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: dark
                ? TerravaHomeColors.nav
                : TerravaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                selected: activeIndex == 0,
                dark: dark,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.map_outlined,
                selectedIcon: Icons.map,
                label: 'Map',
                selected: activeIndex == 1,
                dark: dark,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.bookmark_border,
                selectedIcon: Icons.bookmark,
                label: 'Saved',
                selected: activeIndex == 2,
                dark: dark,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.chat_bubble_outline,
                selectedIcon: Icons.chat_bubble,
                label: 'Messages',
                selected: activeIndex == 3,
                badge: messagesBadge,
                dark: dark,
                onTap: () => onTap(3),
              ),
              _NavItem(
                icon: Icons.person_outline,
                selectedIcon: Icons.person,
                label: 'Profile',
                selected: activeIndex == 4,
                dark: dark,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.dark = false,
    this.badge = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool dark;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = dark
        ? (selected ? Colors.white : const Color(0xFFB7B7B7))
        : (selected ? TerravaColors.primary : TerravaColors.onSurfaceVariant);
    final labelStyle = GoogleFonts.inter(
      fontSize: 11,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: color,
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: selected && dark
            ? BoxDecoration(
                color: TerravaHomeColors.navSelected,
                borderRadius: BorderRadius.circular(18),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? selectedIcon : icon, size: 22, color: color),
                if (badge > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: TerravaColors.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(label, style: labelStyle),
          ],
        ),
      ),
    );
  }
}
