import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/currency_code.dart';
import '../../domain/fuel_price.dart';

class FuelPriceRow extends StatelessWidget {
  const FuelPriceRow({super.key, required this.price});

  final FuelPrice price;

  @override
  Widget build(BuildContext context) {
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
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  price.fuelTypeName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatObservedAt(price.observedAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatAmount(price.amount, price.currency),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatAmount(double amount, CurrencyCode currency) {
  final value = amount.toStringAsFixed(2).replaceAll('.', ',');
  final unit = switch (currency) {
    CurrencyCode.bam => 'KM',
    CurrencyCode.eur => 'EUR',
  };
  return '$value $unit';
}

String _formatObservedAt(DateTime observedAt) {
  final local = observedAt.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return 'Ažurirano $day.$month.${local.year}. $hour:$minute';
}
