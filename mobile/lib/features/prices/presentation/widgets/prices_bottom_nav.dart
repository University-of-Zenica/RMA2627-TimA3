import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class PricesBottomNav extends StatelessWidget {
  const PricesBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: const [
              _NavItem(
                icon: Icons.water_drop_outlined,
                label: 'Cijene',
                selected: true,
              ),
              _NavItem(icon: Icons.location_on_outlined, label: 'Mapa'),
              _NavItem(icon: Icons.alt_route, label: 'Putovanje'),
              _NavItem(icon: Icons.star_border, label: 'Preporuka'),
              _NavItem(icon: Icons.shopping_bag_outlined, label: 'Shop'),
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
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.navInactive;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
