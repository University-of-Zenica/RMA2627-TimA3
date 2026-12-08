import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../prices_ui_state.dart';

Future<PricesFilter?> showPricesFilterSheet({
  required BuildContext context,
  required PricesFilter current,
  required List<String> brands,
}) {
  return showModalBottomSheet<PricesFilter>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return _PricesFilterSheet(current: current, brands: brands);
    },
  );
}

class _PricesFilterSheet extends StatefulWidget {
  const _PricesFilterSheet({required this.current, required this.brands});

  final PricesFilter current;
  final List<String> brands;

  @override
  State<_PricesFilterSheet> createState() => _PricesFilterSheetState();
}

class _PricesFilterSheetState extends State<_PricesFilterSheet> {
  late double? _maxDistanceKm = widget.current.maxDistanceKm;
  late String? _brand = widget.current.brand;

  static const _distances = <double?>[null, 1, 3, 5];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          const Text(
            'Udaljenost',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final distance in _distances)
                ChoiceChip(
                  label: Text(
                    distance == null
                        ? 'Sve'
                        : 'do ${distance.toStringAsFixed(0)} km',
                  ),
                  selected: _maxDistanceKm == distance,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _maxDistanceKm == distance
                        ? Colors.white
                        : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _maxDistanceKm = distance),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Brend', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Svi'),
                selected: _brand == null,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: _brand == null ? Colors.white : AppColors.textPrimary,
                ),
                onSelected: (_) => setState(() => _brand = null),
              ),
              for (final brand in widget.brands)
                ChoiceChip(
                  label: Text(brand),
                  selected: _brand == brand,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _brand == brand
                        ? Colors.white
                        : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _brand = brand),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(
                    context,
                    const PricesFilter(),
                  ),
                  child: const Text('Poništi'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: () => Navigator.pop(
                    context,
                    PricesFilter(maxDistanceKm: _maxDistanceKm, brand: _brand),
                  ),
                  child: const Text('Primijeni'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
