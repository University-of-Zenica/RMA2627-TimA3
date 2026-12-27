import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/route_preview.dart';
import '../map_format.dart';

class MapRouteBanner extends StatelessWidget {
  const MapRouteBanner({super.key, required this.route, required this.onClear});

  final RoutePreview route;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cost = route.estimatedFuelCost;
    return Material(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: const Color(0x14000000),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: [
            const Icon(Icons.alt_route, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                [
                  formatMapDistance(route.distanceKm),
                  formatRouteDuration(route.durationMinutes),
                  if (cost != null)
                    '≈ ${cost < 1 ? cost.toStringAsFixed(1).replaceAll('.', ',') : cost.toStringAsFixed(0)} KM goriva',
                ].join(' · '),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            IconButton(
              onPressed: onClear,
              icon: const Icon(
                Icons.close,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
