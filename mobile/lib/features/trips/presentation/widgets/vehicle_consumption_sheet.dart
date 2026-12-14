import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

Future<double?> showVehicleConsumptionSheet({
  required BuildContext context,
  required double current,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _VehicleConsumptionSheet(current: current),
  );
}

class _VehicleConsumptionSheet extends StatefulWidget {
  const _VehicleConsumptionSheet({required this.current});

  final double current;

  @override
  State<_VehicleConsumptionSheet> createState() =>
      _VehicleConsumptionSheetState();
}

class _VehicleConsumptionSheetState extends State<_VehicleConsumptionSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.current.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Potrošnja vozila',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Unesite potrošnju u l/100 km ako vozilo nije sačuvano na nalogu.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'l/100 km',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final value = double.tryParse(
                  _controller.text.trim().replaceAll(',', '.'),
                );
                if (value == null || value <= 0 || value > 40) return;
                Navigator.pop(context, value);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Sačuvaj'),
            ),
          ),
        ],
      ),
    );
  }
}
