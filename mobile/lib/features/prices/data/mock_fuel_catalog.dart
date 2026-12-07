/// Lokalni mock spreman za zamjenu API odgovorom istog oblika.
abstract final class MockFuelCatalog {
  static const cities = ['Zenica', 'Sarajevo', 'Tuzla', 'Mostar', 'Banja Luka'];

  static List<Map<String, dynamic>> stationsFor(String city) {
    final updatedAt = DateTime.now()
        .subtract(const Duration(hours: 2))
        .toIso8601String();

    return [
      for (final station in _stations)
        if (station['city'] == city)
          {
            ...station,
            'updatedAt': updatedAt,
          },
    ];
  }

  static const _stations = <Map<String, dynamic>>[
    {
      'id': 'zenica-hifa-centar',
      'name': 'Hifa Oil – Centar',
      'brand': 'Hifa Oil',
      'city': 'Zenica',
      'distanceKm': 0.8,
      'prices': {
        'bmb95': 2.59,
        'bmb98': 2.79,
        'diesel': 2.49,
        'dieselPlus': 2.69,
        'autoplin': 1.19,
        'cng': 1.79,
      },
    },
    {
      'id': 'zenica-energopetrol-sjever',
      'name': 'Energopetrol – Sjever',
      'brand': 'Energopetrol',
      'city': 'Zenica',
      'distanceKm': 1.9,
      'prices': {
        'bmb95': 2.62,
        'bmb98': 2.82,
        'diesel': 2.52,
        'dieselPlus': 2.72,
        'autoplin': 1.22,
        'cng': 1.82,
      },
    },
    {
      'id': 'zenica-petrol-istok',
      'name': 'Petrol – Istok',
      'brand': 'Petrol',
      'city': 'Zenica',
      'distanceKm': 2.4,
      'prices': {
        'bmb95': 2.64,
        'bmb98': 2.85,
        'diesel': 2.54,
        'dieselPlus': 2.74,
        'autoplin': 1.24,
        'cng': 1.84,
      },
    },
    {
      'id': 'zenica-pumpa-autoput',
      'name': 'Pumpa – Autoput',
      'brand': '[brend]',
      'city': 'Zenica',
      'distanceKm': 4.1,
      'prices': {
        'bmb95': 2.69,
        'bmb98': 2.90,
        'diesel': 2.57,
        'dieselPlus': 2.77,
        'autoplin': 1.27,
        'cng': 1.87,
      },
    },
    {
      'id': 'zenica-pumpa-zapad',
      'name': 'Pumpa – Zapad',
      'brand': '[brend]',
      'city': 'Zenica',
      'distanceKm': 5.0,
      'prices': {
        'bmb95': 2.71,
        'bmb98': 2.92,
        'diesel': 2.60,
        'dieselPlus': 2.80,
        'autoplin': 1.29,
        'cng': 1.89,
      },
    },
    {
      'id': 'sarajevo-hifa-marijin',
      'name': 'Hifa Oil – Marijin Dvor',
      'brand': 'Hifa Oil',
      'city': 'Sarajevo',
      'distanceKm': 1.2,
      'prices': {
        'bmb95': 2.61,
        'bmb98': 2.81,
        'diesel': 2.51,
        'dieselPlus': 2.71,
        'autoplin': 1.21,
        'cng': 1.81,
      },
    },
    {
      'id': 'sarajevo-petrol-ilidza',
      'name': 'Petrol – Ilidža',
      'brand': 'Petrol',
      'city': 'Sarajevo',
      'distanceKm': 6.4,
      'prices': {
        'bmb95': 2.66,
        'bmb98': 2.86,
        'diesel': 2.55,
        'dieselPlus': 2.75,
        'autoplin': 1.25,
        'cng': 1.85,
      },
    },
    {
      'id': 'tuzla-energopetrol',
      'name': 'Energopetrol – Centar',
      'brand': 'Energopetrol',
      'city': 'Tuzla',
      'distanceKm': 1.1,
      'prices': {
        'bmb95': 2.58,
        'bmb98': 2.78,
        'diesel': 2.48,
        'dieselPlus': 2.68,
        'autoplin': 1.18,
        'cng': 1.78,
      },
    },
    {
      'id': 'mostar-petrol',
      'name': 'Petrol – Mostar',
      'brand': 'Petrol',
      'city': 'Mostar',
      'distanceKm': 2.0,
      'prices': {
        'bmb95': 2.63,
        'bmb98': 2.83,
        'diesel': 2.53,
        'dieselPlus': 2.73,
        'autoplin': 1.23,
        'cng': 1.83,
      },
    },
    {
      'id': 'bl-hifa',
      'name': 'Hifa Oil – Banja Luka',
      'brand': 'Hifa Oil',
      'city': 'Banja Luka',
      'distanceKm': 1.5,
      'prices': {
        'bmb95': 2.57,
        'bmb98': 2.77,
        'diesel': 2.47,
        'dieselPlus': 2.67,
        'autoplin': 1.17,
        'cng': 1.77,
      },
    },
  ];
}
