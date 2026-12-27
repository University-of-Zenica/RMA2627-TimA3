import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/map_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../trips/presentation/widgets/vehicle_consumption_sheet.dart';
import 'recommended_controller.dart';
import 'recommended_ui_state.dart';
import 'widgets/best_station_card.dart';
import 'widgets/filter_pill.dart';
import 'widgets/fuel_type_sheet.dart';
import 'widgets/liters_sheet.dart';
import 'widgets/other_option_card.dart';
import 'recommended_format.dart';

class RecommendedScreen extends ConsumerWidget {
  const RecommendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(recommendedControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Greška pri učitavanju preporuke: $error',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () =>
                        ref.invalidate(recommendedControllerProvider),
                    child: const Text('Pokušaj ponovo'),
                  ),
                ],
              ),
            ),
          ),
          data: (state) => _RecommendedBody(state: state),
        ),
      ),
    );
  }
}

class _RecommendedBody extends ConsumerWidget {
  const _RecommendedBody({required this.state});

  final RecommendedUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(recommendedControllerProvider.notifier);
    final best = state.best;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          children: [
            const Text(
              'Preporučeno',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Optimalna pumpa za tvoj tank',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilterPill(
                  label: 'Moje vozilo',
                  selected: false,
                  onTap: () async {
                    final value = await showVehicleConsumptionSheet(
                      context: context,
                      current: state.consumptionLitersPer100Km,
                    );
                    if (value != null) {
                      await controller.setVehicleConsumption(value);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterPill(
                  label: state.selectedFuelType.name,
                  selected: true,
                  onTap: () async {
                    final selected = await showFuelTypeSheet(
                      context: context,
                      fuelTypes: state.fuelTypes,
                      selected: state.selectedFuelType,
                    );
                    if (selected != null) {
                      await controller.selectFuelType(selected);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterPill(
                  label: formatLiters(state.litersToRefuel),
                  selected: false,
                  onTap: () async {
                    final value = await showLitersSheet(
                      context: context,
                      current: state.litersToRefuel,
                    );
                    if (value != null) {
                      await controller.setLitersToRefuel(value);
                    }
                  },
                ),
              ],
            ),
            if (state.isRefreshing) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(minHeight: 2),
            ],
            const SizedBox(height: 16),
            if (best != null)
              BestStationCard(
                best: best,
                litersToRefuel: state.litersToRefuel,
                extraTripCost: state.extraTripCost,
                savingsVsAverage: state.savingsVsAverage,
                onNavigate: () => _openNavigation(context, state),
              ),
            const SizedBox(height: 22),
            const Text(
              'Ostale opcije',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (state.otherOptions.isEmpty)
              const Text(
                'Nema drugih pumpi za odabrano gorivo.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              for (final option in state.otherOptions) ...[
                OtherOptionCard(option: option),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _openNavigation(
    BuildContext context,
    RecommendedUiState state,
  ) async {
    final best = state.best;
    if (best == null) return;

    final opened = await MapLauncher.openDrivingDirections(
      originLatitude: state.currentLatitude,
      originLongitude: state.currentLongitude,
      destinationLatitude: best.latitude,
      destinationLongitude: best.longitude,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nije moguće otvoriti navigaciju.')),
      );
    }
  }
}
