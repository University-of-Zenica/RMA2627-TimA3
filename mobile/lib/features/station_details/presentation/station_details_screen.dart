import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import 'station_details_controller.dart';
import 'station_details_state.dart';
import 'widgets/fuel_price_row.dart';
import 'widgets/station_details_header.dart';
import 'widgets/station_info_section.dart';

class StationDetailsScreen extends ConsumerWidget {
  const StationDetailsScreen({super.key, required this.stationId});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stationDetailsControllerProvider(stationId));
    final controller = ref.read(
      stationDetailsControllerProvider(stationId).notifier,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detalji pumpe'),
      ),
      body: SafeArea(
        child: switch (state) {
          StationDetailsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          StationDetailsError(:final message) => _ErrorBody(
            message: message,
            onRetry: controller.load,
          ),
          StationDetailsSuccess() => _SuccessBody(
            state: state,
            onFavoriteToggle: controller.toggleFavorite,
          ),
        },
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Pokušaj ponovo'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessBody extends StatelessWidget {
  const _SuccessBody({
    required this.state,
    required this.onFavoriteToggle,
  });

  final StationDetailsSuccess state;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final station = state.station;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            StationDetailsHeader(
              station: station,
              isFavorite: state.isFavorite,
              onFavoriteToggle: onFavoriteToggle,
            ),
            const SizedBox(height: 12),
            StationInfoSection(station: station),
            const SizedBox(height: 20),
            const Text(
              'Cijene goriva',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (station.prices.isEmpty)
              const Text(
                'Nema dostupnih cijena za ovu pumpu.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              for (var i = 0; i < station.prices.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                FuelPriceRow(price: station.prices[i]),
              ],
          ],
        ),
      ),
    );
  }
}
