import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../directory_category_filter.dart';

class DirectoryCategoryChips extends StatelessWidget {
  const DirectoryCategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DirectoryCategoryFilter selected;
  final ValueChanged<DirectoryCategoryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in DirectoryCategoryFilter.values) ...[
            _CategoryChip(
              label: filter.label,
              selected: filter == selected,
              onTap: () => onSelected(filter),
            ),
            if (filter != DirectoryCategoryFilter.values.last)
              const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
