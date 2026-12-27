import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../map_format.dart';

class MapPriceMarker extends StatelessWidget {
  const MapPriceMarker({
    super.key,
    required this.price,
    required this.highlighted,
    required this.onTap,
  });

  final double? price;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPrice = price != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: hasPrice ? 10 : 8,
          vertical: hasPrice ? 6 : 7,
        ),
        decoration: BoxDecoration(
          color: highlighted ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: highlighted
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.45),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: hasPrice
            ? Text(
                formatMapPrice(price),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: highlighted ? Colors.white : AppColors.primary,
                ),
              )
            : Icon(
                Icons.local_gas_station,
                size: 16,
                color: highlighted ? Colors.white : AppColors.primary,
              ),
      ),
    );
  }
}
