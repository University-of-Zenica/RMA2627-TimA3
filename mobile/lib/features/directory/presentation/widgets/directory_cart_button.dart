import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class DirectoryCartButton extends StatelessWidget {
  const DirectoryCartButton({
    super.key,
    required this.itemCount,
    this.onPressed,
  });

  final int itemCount;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: onPressed ?? () {},
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(_cartLabel(itemCount)),
      ),
    );
  }
}

String _cartLabel(int count) {
  if (count % 100 >= 11 && count % 100 <= 14) {
    return 'Korpa · $count stavki';
  }
  final noun = switch (count % 10) {
    1 => 'stavka',
    2 || 3 || 4 => 'stavke',
    _ => 'stavki',
  };
  return 'Korpa · $count $noun';
}
