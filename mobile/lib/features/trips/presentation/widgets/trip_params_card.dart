import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/trip_place.dart';
import '../../domain/trip_plan.dart';
import 'trip_pill_button.dart';

class TripParamsCard extends StatelessWidget {
  const TripParamsCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.vehicle,
    required this.dayCount,
    required this.onOriginTap,
    required this.onDestinationTap,
    required this.onVehicleTap,
    required this.onDayCountSelected,
  });

  final TripPlace origin;
  final TripPlace destination;
  final VehicleInfo vehicle;
  final int dayCount;
  final VoidCallback onOriginTap;
  final VoidCallback onDestinationTap;
  final VoidCallback onVehicleTap;
  final ValueChanged<int> onDayCountSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _ParamRow(
            label: 'Polazak',
            value: origin.label,
            onTap: onOriginTap,
          ),
          const Divider(height: 22, color: AppColors.border),
          _ParamRow(
            label: 'Odredište',
            value: destination.label,
            onTap: onDestinationTap,
          ),
          const Divider(height: 22, color: AppColors.border),
          _ParamRow(
            label: 'Vozilo',
            value: vehicle.displayLabel,
            onTap: onVehicleTap,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TripPillButton(
                label: '1 dan',
                selected: dayCount == 1,
                onTap: () => onDayCountSelected(1),
                expanded: true,
              ),
              const SizedBox(width: 8),
              TripPillButton(
                label: '2 dana',
                selected: dayCount == 2,
                onTap: () => onDayCountSelected(2),
                expanded: true,
              ),
              const SizedBox(width: 8),
              TripPillButton(
                label: '3 dana',
                selected: dayCount == 3,
                onTap: () => onDayCountSelected(3),
                expanded: true,
              ),
              const SizedBox(width: 8),
              TripPillButton(
                label: '4+',
                selected: dayCount >= 4,
                onTap: () => onDayCountSelected(dayCount >= 4 ? dayCount : 4),
                expanded: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParamRow extends StatelessWidget {
  const _ParamRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right,
            size: 20,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
