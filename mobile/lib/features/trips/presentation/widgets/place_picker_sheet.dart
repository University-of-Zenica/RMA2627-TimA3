import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/trip_place.dart';

Future<TripPlace?> showPlacePickerSheet({
  required BuildContext context,
  required String title,
  required List<MapCity> cities,
  required Future<List<TripPlace>> Function(String query) searchPlaces,
  TripPlace? extras,
}) {
  return showModalBottomSheet<TripPlace>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return _PlacePickerSheet(
        title: title,
        cities: cities,
        searchPlaces: searchPlaces,
        extras: extras,
      );
    },
  );
}

class _PlacePickerSheet extends StatefulWidget {
  const _PlacePickerSheet({
    required this.title,
    required this.cities,
    required this.searchPlaces,
    this.extras,
  });

  final String title;
  final List<MapCity> cities;
  final Future<List<TripPlace>> Function(String query) searchPlaces;
  final TripPlace? extras;

  @override
  State<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<_PlacePickerSheet> {
  final _controller = TextEditingController();
  List<TripPlace> _results = const [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await widget.searchPlaces(trimmed);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Pretraga nije uspjela.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final presets = <TripPlace>[
      for (final city in widget.cities)
        TripPlace(
          label: city.name,
          latitude: city.latitude,
          longitude: city.longitude,
        ),
      if (widget.extras != null) widget.extras!,
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Pretraži mjesto…',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            onChanged: _search,
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            )
          else
            SizedBox(
              height: 320,
              child: ListView(
                children: [
                  if (_results.isNotEmpty) ...[
                    const Text(
                      'Rezultati pretrage',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final place in _results)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(place.label),
                        onTap: () => Navigator.pop(context, place),
                      ),
                    const Divider(),
                  ],
                  const Text(
                    'Gradovi',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final place in presets)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(place.label),
                      onTap: () => Navigator.pop(context, place),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
