import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import 'price_format.dart';
import 'prices_controller.dart';
import 'prices_ui_state.dart';
import 'widgets/fuel_category_chips.dart';
import 'widgets/prices_filter_sheet.dart';
import 'widgets/prices_header.dart';
import 'widgets/prices_sort_bar.dart';
import 'widgets/station_price_card.dart';

class FuelPricesScreen extends ConsumerWidget {
  const FuelPricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(pricesControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ErrorBody(
            message: _pricesErrorMessage(error),
            onRetry: () => ref.read(pricesControllerProvider.notifier).retry(),
          ),
          data: (state) => _PricesBody(state: state),
        ),
      ),
    );
  }
}

class _PricesBody extends ConsumerWidget {
  const _PricesBody({required this.state});

  final PricesUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(pricesControllerProvider.notifier);
    final stations = state.visibleStations;
    final cheapestId = state.cheapestStationId;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PricesHeader(
                    city: state.city,
                    cities: state.cities,
                    onCitySelected: controller.selectCity,
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Cijene goriva',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatUpdatedAgo(state.updatedAt),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FuelCategoryChips(
                    selected: state.category,
                    onSelected: controller.selectCategory,
                  ),
                  const SizedBox(height: 12),
                  PricesSortBar(
                    sort: state.sort,
                    filterActive: state.filter.isActive,
                    onSortSelected: controller.selectSort,
                    onFilterPressed: () async {
                      final result = await showPricesFilterSheet(
                        context: context,
                        current: state.filter,
                        brands: state.brands,
                      );
                      if (result != null) controller.applyFilter(result);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: stations.isEmpty
                  ? const Center(
                      child: Text(
                        'Nema pumpi za odabrani filter.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      itemCount: stations.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final station = stations[index];
                        return GestureDetector(
                          onTap: () => context.push('/stations/${station.id}'),
                          child: StationPriceCard(
                            station: station,
                            category: state.category,
                            isCheapest: station.id == cheapestId,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String _pricesErrorMessage(Object error) {
  if (error is DioException) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Nema veze sa serverom.';
    }
    return error.message ?? 'Greška pri učitavanju cijena goriva.';
  }
  return 'Greška pri učitavanju cijena goriva.';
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
