import 'package:flutter/material.dart';

void main() {
  runApp(const GorivoBAApp());
}

/// Ulazna tačka klijenta. Feature ekrani idu u `lib/features/`.
class GorivoBAApp extends StatelessWidget {
  const GorivoBAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'GorivoBA',
      home: Scaffold(
        body: Center(child: Text('GorivoBA')),
      ),
    );
  }
}
