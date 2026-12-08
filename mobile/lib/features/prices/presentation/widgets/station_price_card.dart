import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/fuel_station.dart';
import '../../domain/fuel_type.dart';
import '../price_format.dart';

class StationPriceCard extends StatelessWidget {
  const StationPriceCard({
    super.key,
    required this.station,
    required this.category,
    required this.isCheapest,
  });

  final FuelStation station;
  final FuelCategory category;
  final bool isCheapest;

  @override
  Widget build(BuildContext context) {
    final fuels = category.displayedFuels;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatDistanceKm(station.distanceKm)} · ${station.brand}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (isCheapest) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.badgeBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Najjeftinije',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.badgeText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          _PriceColumn(
            label: fuels.$1.label,
            price: formatPrice(station.priceOf(fuels.$1)),
            highlighted: true,
          ),
          const SizedBox(width: 16),
          _PriceColumn(
            label: fuels.$2.label,
            price: formatPrice(station.priceOf(fuels.$2)),
            highlighted: false,
          ),
        ],
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({
    required this.label,
    required this.price,
    required this.highlighted,
  });

  final String label;
  final String price;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          price,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: highlighted ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
