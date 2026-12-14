import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/map_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/route_optimization.dart';
import '../domain/trip_place.dart';
import 'trip_format.dart';
import 'trips_controller.dart';
import 'trips_ui_state.dart';
import 'widgets/trip_day_card.dart';
import 'widgets/trip_params_card.dart';
import 'widgets/trip_pill_button.dart';
import 'widgets/place_picker_sheet.dart';
import 'widgets/vehicle_consumption_sheet.dart';

class TripPlannerScreen extends ConsumerWidget {
  const TripPlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(tripsControllerProvider);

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
                    'Greška pri učitavanju plana: $error',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(tripsControllerProvider),
                    child: const Text('Pokušaj ponovo'),
                  ),
                ],
              ),
            ),
          ),
          data: (state) => _TripPlannerBody(state: state),
        ),
      ),
    );
  }
}

class _TripPlannerBody extends ConsumerWidget {
  const _TripPlannerBody({required this.state});

  final TripsUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(tripsControllerProvider.notifier);
    final plan = state.plan;
    final selectedDay = state.selectedDay;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  const Text(
                    'Planer putovanja',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TripParamsCard(
                    origin: state.origin,
                    destination: state.destination,
                    vehicle: state.vehicle,
                    dayCount: state.dayCount,
                    onOriginTap: () async {
                      final place = await showPlacePickerSheet(
                        context: context,
                        title: 'Odaberi polazak',
                        cities: state.cities,
                        searchPlaces: controller.searchPlaces,
                      );
                      if (place != null) await controller.setOrigin(place);
                    },
                    onDestinationTap: () async {
                      final place = await showPlacePickerSheet(
                        context: context,
                        title: 'Odaberi odredište',
                        cities: state.cities,
                        searchPlaces: controller.searchPlaces,
                        extras: const TripPlace(
                          label: 'Dubrovnik',
                          latitude: 42.6507,
                          longitude: 18.0944,
                        ),
                      );
                      if (place != null) {
                        await controller.setDestination(place);
                      }
                    },
                    onVehicleTap: () async {
                      final value = await showVehicleConsumptionSheet(
                        context: context,
                        current: state.vehicle.consumptionLitersPer100Km,
                      );
                      if (value != null) {
                        await controller.setVehicleConsumption(value);
                      }
                    },
                    onDayCountSelected: (days) async {
                      if (days >= 4 && state.dayCount < 4) {
                        final picked = await _pickExtraDays(context);
                        if (picked != null) {
                          await controller.selectDayCount(picked);
                        }
                        return;
                      }
                      await controller.selectDayCount(days);
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (final mode in RouteOptimization.values) ...[
                        TripPillButton(
                          label: mode.label,
                          selected: state.optimization == mode,
                          onTap: () => controller.selectOptimization(mode),
                          expanded: true,
                        ),
                        if (mode != RouteOptimization.values.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.isRefreshing)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  if (plan != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${dayCountLabel(plan.dayCount)} · ${formatDistanceKm(plan.totalDistanceKm)}',
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          formatFuelCost(plan.estimatedFuelCostKm),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    for (final segment in plan.segments) ...[
                      TripDayCard(
                        segment: segment,
                        selected: segment.dayNumber == selectedDay,
                        onTap: () => controller.selectDay(segment.dayNumber),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: plan == null
                      ? null
                      : () => _openNavigation(context, state),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.border,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Pokreni navigaciju – dan $selectedDay',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNavigation(BuildContext context, TripsUiState state) async {
    final plan = state.plan;
    if (plan == null || plan.segments.isEmpty) return;

    final segment = plan.segments.firstWhere(
      (s) => s.dayNumber == state.selectedDay,
      orElse: () => plan.segments.first,
    );

    final opened = await MapLauncher.openDrivingDirections(
      originLatitude: segment.from.latitude,
      originLongitude: segment.from.longitude,
      destinationLatitude: segment.to.latitude,
      destinationLongitude: segment.to.longitude,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nije moguće otvoriti navigaciju.')),
      );
    }
  }

  Future<int?> _pickExtraDays(BuildContext context) async {
    return showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Broj dana'),
          children: [
            for (var d = 4; d <= 7; d++)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, d),
                child: Text(dayCountLabel(d)),
              ),
          ],
        );
      },
    );
  }
}
