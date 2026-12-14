import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_bottom_nav.dart';

/// Zadržano radi kompatibilnosti; shell navigacija koristi [AppBottomNav].
class PricesBottomNav extends StatelessWidget {
  const PricesBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppBottomNav(currentIndex: 0);
  }
}
