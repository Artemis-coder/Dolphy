import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/airport_step.dart';
import '../../domain/entities/flight_info.dart';
import '../../domain/utils/airport_lookup.dart';

/// Interface pour la gestion des données de vol.
abstract class FlightRepository {
  Future<FlightInfo> getFlightDetails(String flightNumber);
  Stream<FlightUpdate> watchFlightStatus(String flightNumber);
  
  // Persistence - Current Journey
  Future<void> cacheJourney(FlightInfo flight, List<AirportStep> steps);
  Future<Map<String, dynamic>?> getCachedJourney();
  
  // Persistence - History
  Future<void> addToHistory(FlightInfo flight, List<AirportStep> steps);
  Future<List<Map<String, dynamic>>> getHistory();
  Future<void> clearHistory();
}

/// Service implémentant la logique de mise à jour en temps réel et le cache offline.
class FlightApiService implements FlightRepository {
  static const String _cacheKey = 'cached_journey';
  static const String _historyKey = 'flights_history';

  @override
  Future<FlightInfo> getFlightDetails(String flightNumber) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Utilisation des normes IATA réelles basées sur le numéro de vol
    final route = AirportLookup.getFlightRoute(flightNumber);
    final depCode = route['dep']!;
    final arrCode = route['arr']!;
    
    final depCity = AirportLookup.getCity(depCode);
    final arrCity = AirportLookup.getCity(arrCode);

    return FlightInfo(
      flightNumber: flightNumber.toUpperCase(),
      airline: _getAirlineName(flightNumber),
      departureAirport: depCode,
      departureCity: depCity,
      arrivalAirport: arrCode,
      arrivalCity: arrCity,
      scheduledDeparture: DateTime.now().add(const Duration(hours: 3)),
      departureGate: _getRandomGate(),
      terminal: _getRandomTerminal(),
    );
  }

  String _getAirlineName(String flightNumber) {
    if (flightNumber.startsWith('AF')) return "Air France";
    if (flightNumber.startsWith('TU')) return "Tunisair";
    if (flightNumber.startsWith('ET')) return "Ethiopian Airlines";
    if (flightNumber.startsWith('HF')) return "Air Côte d'Ivoire";
    return "Airline";
  }

  String _getRandomGate() => ['A12', 'F42', 'B08', 'C15', 'G22'][DateTime.now().minute % 5];
  String _getRandomTerminal() => ['1', '2E', '3', '2F', 'T2'][DateTime.now().minute % 5];

  @override
  Stream<FlightUpdate> watchFlightStatus(String flightNumber) async* {
    while (true) {
      await Future.delayed(const Duration(minutes: 5));
      yield FlightUpdate(
        flightNumber: flightNumber,
        newGate: _getRandomGate(),
        newStatus: FlightStatus.onTime,
        newEstimatedDeparture: DateTime.now().add(const Duration(hours: 3)),
      );
    }
  }

  @override
  Future<void> cacheJourney(FlightInfo flight, List<AirportStep> steps) async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'flight': flight.toJson(),
      'steps': steps.map((s) => s.toJson()).toList(),
    };
    await prefs.setString(_cacheKey, jsonEncode(data));
  }

  @override
  Future<Map<String, dynamic>?> getCachedJourney() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_cacheKey);
    if (jsonStr == null) return null;
    try {
      return jsonDecode(jsonStr);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addToHistory(FlightInfo flight, List<AirportStep> steps) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();
    
    history.removeWhere((item) => FlightInfo.fromJson(item['flight']).flightNumber == flight.flightNumber);
    
    final newItem = {
      'flight': flight.toJson(),
      'steps': steps.map((s) => s.toJson()).toList(),
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    history.insert(0, newItem);
    await prefs.setString(_historyKey, jsonEncode(history));
  }

  @override
  Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_historyKey);
    if (jsonStr == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(jsonStr);
      return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
