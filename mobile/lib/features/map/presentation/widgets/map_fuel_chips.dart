import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../prices/domain/fuel_type.dart';

class MapFuelChips extends StatelessWidget {
  const MapFuelChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final FuelCategory selected;
  final ValueChanged<FuelCategory> onSelected;

  static const _categories = [
    FuelCategory.petrol,
    FuelCategory.diesel,
    FuelCategory.lpg,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final category in _categories) ...[
          _Chip(
            label: category.label,
            selected: category == selected,
            onTap: () => onSelected(category),
          ),
          if (category != _categories.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      elevation: selected ? 0 : 1,
      shadowColor: const Color(0x14000000),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.chipBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
