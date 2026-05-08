class AirportLookup {
  static const Map<String, String> _iataToCity = {
    'CDG': 'Paris',
    'JFK': 'New York',
    'ABJ': 'Abidjan',
    'LBV': 'Libreville',
    'DXB': 'Dubaï',
    'LHR': 'Londres',
    'DLA': 'Douala',
    'DKR': 'Dakar',
    'LOS': 'Lagos',
    'ADD': 'Addis-Abeba',
    'TUN': 'Tunis',
    'CMN': 'Casablanca',
    'ORY': 'Paris (Orly)',
    'FRA': 'Francfort',
    'IST': 'Istanbul',
    'BKO': 'Bamako',
    'OUA': 'Ouagadougou',
    'ACC': 'Accra',
    'NBO': 'Nairobi',
    'JNB': 'Johannesburg',
    'DAC': 'Dhaka', // Bangladesh
    'BOM': 'Mumbai', // India
    'PEK': 'Pékin', // China
    'HND': 'Tokyo', // Japan
    'GIG': 'Rio de Janeiro', // Brésil
  };

  // Mapping ISO Country Code -> Main Airport Code
  static const Map<String, String> _isoToIata = {
    'CI': 'ABJ', // Côte d'Ivoire
    'FR': 'CDG', // France
    'GA': 'LBV', // Gabon
    'SN': 'DKR', // Sénégal
    'CM': 'DLA', // Cameroun
    'AE': 'DXB', // Émirats
    'GB': 'LHR', // Royaume-Uni
    'US': 'JFK', // USA
    'BD': 'DAC', // Bangladesh
    'IN': 'BOM', // Inde
    'MA': 'CMN', // Maroc
    'TN': 'TUN', // Tunisie
    'ET': 'ADD', // Éthiopie
    'ML': 'BKO', // Mali
    'BF': 'OUA', // Burkina
    'GH': 'ACC', // Ghana
    'KE': 'NBO', // Kenya
    'ZA': 'JNB', // Afrique du Sud
  };

  static String getCity(String code) {
    final upperCode = code.toUpperCase();
    // 1. Chercher par IATA
    if (_iataToCity.containsKey(upperCode)) return _iataToCity[upperCode]!;
    
    // 2. Chercher par ISO (si c'est un code pays)
    if (_isoToIata.containsKey(upperCode)) {
      final iata = _isoToIata[upperCode]!;
      return _iataToCity[iata] ?? 'Ville Principale';
    }

    return 'Ville inconnue';
  }

  static String getIataFromIso(String isoCode) {
    return _isoToIata[isoCode.toUpperCase()] ?? isoCode.toUpperCase().substring(0, 3);
  }

  static Map<String, String> getFlightRoute(String flightNumber) {
    final cleanNumber = flightNumber.toUpperCase();
    if (cleanNumber.contains('AF')) return {'dep': 'CDG', 'arr': 'ABJ'};
    if (cleanNumber.contains('TU')) return {'dep': 'TUN', 'arr': 'ORY'};
    if (cleanNumber.contains('ET')) return {'dep': 'ADD', 'arr': 'LBV'};
    if (cleanNumber.contains('HF')) return {'dep': 'ABJ', 'arr': 'DLA'};
    return {'dep': 'ABJ', 'arr': 'LBV'};
  }
}
