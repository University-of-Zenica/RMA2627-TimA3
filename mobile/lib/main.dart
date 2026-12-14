import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const GorivoBAApp());
}

/// Ulazna tačka klijenta. Feature ekrani idu u `lib/features/`.
class GorivoBAApp extends StatelessWidget {
  const GorivoBAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp.router(
        title: 'GorivoBA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: goRouter,
      ),
    );
  }
}
