import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/recommend_fuel_stop.dart';
import '../recommended_format.dart';

class BestStationCard extends StatelessWidget {
  const BestStationCard({
    super.key,
    required this.best,
    required this.litersToRefuel,
    required this.extraTripCost,
    required this.savingsVsAverage,
    required this.onNavigate,
  });

  final RecommendFuelStop best;
  final double litersToRefuel;
  final double? extraTripCost;
  final double? savingsVsAverage;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.badgeBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Najisplativije',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.badgeText,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            best.stationName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatKmAmount(best.estimatedFuelCost),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'ukupno za ${formatLiters(litersToRefuel)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            label: 'Cijena goriva',
            value: formatPricePerLiter(best.fuelPrice),
          ),
          _DetailRow(
            label: 'Udaljenost',
            value: formatDistanceKm(best.detourKm),
          ),
          _DetailRow(
            label: 'Dodatni trošak puta',
            value: extraTripCost == null
                ? '—'
                : formatKmAmount(extraTripCost!),
          ),
          _DetailRow(
            label: 'Ušteda u odnosu na prosjek',
            value: savingsVsAverage == null
                ? '—'
                : formatKmAmount(savingsVsAverage!),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onNavigate,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Navigiraj',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
