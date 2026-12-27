import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/fuel_type.dart';

Future<FuelType?> showFuelTypeSheet({
  required BuildContext context,
  required List<FuelType> fuelTypes,
  required FuelType selected,
}) {
  return showModalBottomSheet<FuelType>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vrsta goriva',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              for (final type in fuelTypes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(type.name),
                  trailing: type.id == selected.id
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(context, type),
                ),
            ],
          ),
        ),
      );
    },
  );
}
