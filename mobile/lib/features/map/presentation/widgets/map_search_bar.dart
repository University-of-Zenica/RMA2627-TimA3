import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/place_hit.dart';

class MapSearchBar extends StatefulWidget {
  const MapSearchBar({
    super.key,
    required this.city,
    required this.stationCount,
    required this.controller,
    required this.focusNode,
    required this.searching,
    required this.results,
    required this.onChanged,
    required this.onClear,
    required this.onPlaceSelected,
  });

  final String city;
  final int stationCount;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool searching;
  final List<PlaceHit> results;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final ValueChanged<PlaceHit> onPlaceSelected;

  @override
  State<MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends State<MapSearchBar> {
  static const _unfocusedCityColor = Color(0xFF5C6360);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
    widget.focusNode.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(covariant MapSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_rebuild);
      widget.focusNode.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    widget.focusNode.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    final hasText = widget.controller.text.isNotEmpty;
    final showClear = focused && hasText;
    final showResults = widget.searching || widget.results.isNotEmpty;

    return Column(
      children: [
        Material(
          color: AppColors.surface,
          elevation: 3,
          shadowColor: const Color(0x1A000000),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    onChanged: widget.onChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: widget.city,
                      hintStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _unfocusedCityColor,
                      ),
                      border: InputBorder.none,
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: focused
                          ? AppColors.textPrimary
                          : _unfocusedCityColor,
                    ),
                  ),
                ),
                if (showClear)
                  ExcludeFocus(
                    child: IconButton(
                      onPressed: widget.onClear,
                      tooltip: 'Obriši',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                Text(
                  'Pumpe u gradu: ${widget.stationCount}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showResults) ...[
          const SizedBox(height: 8),
          Material(
            color: AppColors.surface,
            elevation: 3,
            shadowColor: const Color(0x1A000000),
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: widget.searching
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : widget.results.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Nema rezultata za ovu pretragu.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: widget.results.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final hit = widget.results[index];
                        return ListTile(
                          dense: true,
                          leading: Icon(switch (hit.kind) {
                            PlaceHitKind.city => Icons.location_city_outlined,
                            PlaceHitKind.station =>
                              Icons.local_gas_station_outlined,
                            PlaceHitKind.address => Icons.place_outlined,
                          }, color: AppColors.primary),
                          title: Text(
                            hit.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: hit.subtitle == null
                              ? null
                              : Text(
                                  hit.subtitle!,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                          onTap: () => widget.onPlaceSelected(hit),
                        );
                      },
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
