import '../../prices/domain/fuel_type.dart';
import '../domain/map_city.dart';
import '../domain/map_station.dart';

abstract final class MapFallbackCatalog {
  static const cities = [
    MapCity(
      id: 'zenica',
      name: 'Zenica',
      latitude: 44.2034,
      longitude: 17.9078,
    ),
    MapCity(
      id: 'sarajevo',
      name: 'Sarajevo',
      latitude: 43.8563,
      longitude: 18.4131,
    ),
    MapCity(id: 'tuzla', name: 'Tuzla', latitude: 44.5384, longitude: 18.6671),
    MapCity(
      id: 'mostar',
      name: 'Mostar',
      latitude: 43.3438,
      longitude: 17.8078,
    ),
    MapCity(
      id: 'banja-luka',
      name: 'Banja Luka',
      latitude: 44.7722,
      longitude: 17.1910,
    ),
  ];

  static MapCity cityByName(String name) {
    return cities.firstWhere(
      (city) => city.name.toLowerCase() == name.toLowerCase(),
      orElse: () => cities.first,
    );
  }

  static List<MapStation> stationsFor(String cityName) {
    return _stations.where((station) => station.city == cityName).toList();
  }

  static const _stations = <MapStation>[
    MapStation(
      id: 'zenica-hifa-centar',
      name: 'Hifa Oil – Centar',
      brand: 'Hifa Oil',
      city: 'Zenica',
      latitude: 44.2018,
      longitude: 17.9072,
      distanceKm: 0.8,
      openingHours: 'Pon-Ned 00:00-24:00',
      prices: {
        FuelType.bmb95: 2.59,
        FuelType.bmb98: 2.79,
        FuelType.diesel: 2.49,
        FuelType.dieselPlus: 2.69,
        FuelType.autoplin: 1.19,
        FuelType.cng: 1.79,
      },
    ),
    MapStation(
      id: 'zenica-energopetrol-sjever',
      name: 'Energopetrol – Sjever',
      brand: 'Energopetrol',
      city: 'Zenica',
      latitude: 44.2146,
      longitude: 17.9118,
      distanceKm: 1.9,
      openingHours: 'Pon-Ned 05:00-23:00',
      prices: {
        FuelType.bmb95: 2.62,
        FuelType.bmb98: 2.82,
        FuelType.diesel: 2.52,
        FuelType.dieselPlus: 2.72,
        FuelType.autoplin: 1.22,
        FuelType.cng: 1.82,
      },
    ),
    MapStation(
      id: 'zenica-petrol-istok',
      name: 'Petrol – Istok',
      brand: 'Petrol',
      city: 'Zenica',
      latitude: 44.2068,
      longitude: 17.9214,
      distanceKm: 2.4,
      openingHours: 'Pon-Ned 06:00-22:00',
      prices: {
        FuelType.bmb95: 2.64,
        FuelType.bmb98: 2.85,
        FuelType.diesel: 2.54,
        FuelType.dieselPlus: 2.74,
        FuelType.autoplin: 1.24,
        FuelType.cng: 1.84,
      },
    ),
    MapStation(
      id: 'zenica-pumpa-zapad',
      name: 'Pumpa – Zapad',
      brand: 'Hifa Petrol',
      city: 'Zenica',
      latitude: 44.1984,
      longitude: 17.8926,
      distanceKm: 1.6,
      openingHours: 'Pon-Ned 06:00-23:00',
      prices: {
        FuelType.bmb95: 2.66,
        FuelType.bmb98: 2.86,
        FuelType.diesel: 2.55,
        FuelType.dieselPlus: 2.75,
        FuelType.autoplin: 1.25,
        FuelType.cng: 1.85,
      },
    ),
    MapStation(
      id: 'zenica-pumpa-autoput',
      name: 'Pumpa – Autoput',
      brand: 'Petrol',
      city: 'Zenica',
      latitude: 44.1912,
      longitude: 17.9158,
      distanceKm: 4.1,
      openingHours: 'Pon-Ned 00:00-24:00',
      prices: {
        FuelType.bmb95: 2.69,
        FuelType.bmb98: 2.90,
        FuelType.diesel: 2.57,
        FuelType.dieselPlus: 2.77,
        FuelType.autoplin: 1.27,
        FuelType.cng: 1.87,
      },
    ),
    MapStation(
      id: 'zenica-hifa-jug',
      name: 'Hifa Oil – Jug',
      brand: 'Hifa Oil',
      city: 'Zenica',
      latitude: 44.1888,
      longitude: 17.9044,
      distanceKm: 5.0,
      openingHours: 'Pon-Ned 06:00-22:00',
      prices: {
        FuelType.bmb95: 2.71,
        FuelType.bmb98: 2.92,
        FuelType.diesel: 2.60,
        FuelType.dieselPlus: 2.80,
        FuelType.autoplin: 1.29,
        FuelType.cng: 1.89,
      },
    ),
    MapStation(
      id: 'sarajevo-hifa-marijin',
      name: 'Hifa Oil – Marijin Dvor',
      brand: 'Hifa Oil',
      city: 'Sarajevo',
      latitude: 43.8560,
      longitude: 18.3990,
      distanceKm: 1.2,
      openingHours: 'Pon-Ned 00:00-24:00',
      prices: {
        FuelType.bmb95: 2.61,
        FuelType.diesel: 2.51,
        FuelType.autoplin: 1.21,
      },
    ),
    MapStation(
      id: 'tuzla-energopetrol',
      name: 'Energopetrol – Centar',
      brand: 'Energopetrol',
      city: 'Tuzla',
      latitude: 44.5370,
      longitude: 18.6700,
      distanceKm: 1.1,
      openingHours: 'Pon-Ned 06:00-22:00',
      prices: {
        FuelType.bmb95: 2.58,
        FuelType.diesel: 2.48,
        FuelType.autoplin: 1.18,
      },
    ),
    MapStation(
      id: 'mostar-petrol',
      name: 'Petrol – Mostar',
      brand: 'Petrol',
      city: 'Mostar',
      latitude: 43.3430,
      longitude: 17.8085,
      distanceKm: 2.0,
      openingHours: 'Pon-Ned 06:00-22:00',
      prices: {
        FuelType.bmb95: 2.63,
        FuelType.diesel: 2.53,
        FuelType.autoplin: 1.23,
      },
    ),
    MapStation(
      id: 'bl-hifa',
      name: 'Hifa Oil – Banja Luka',
      brand: 'Hifa Oil',
      city: 'Banja Luka',
      latitude: 44.7750,
      longitude: 17.1870,
      distanceKm: 1.5,
      openingHours: 'Pon-Ned 00:00-24:00',
      prices: {
        FuelType.bmb95: 2.57,
        FuelType.diesel: 2.47,
        FuelType.autoplin: 1.17,
      },
    ),
  ];
}
