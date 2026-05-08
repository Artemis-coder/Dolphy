import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/airport_step.dart';
import '../../domain/entities/flight_info.dart';
import '../../data/repositories/flight_repository_impl.dart';
import '../../domain/utils/airport_lookup.dart';

final flightRepositoryProvider = Provider<FlightRepository>((ref) {
  return FlightApiService();
});

class JourneyState {
  final FlightInfo? flight;
  final List<AirportStep> steps;
  final bool isLoading;
  final bool isFinished;

  JourneyState({
    this.flight,
    this.steps = const [],
    this.isLoading = false,
    this.isFinished = false,
  });

  JourneyState copyWith({
    FlightInfo? flight,
    List<AirportStep>? steps,
    bool? isLoading,
    bool? isFinished,
  }) {
    return JourneyState(
      flight: flight ?? this.flight,
      steps: steps ?? this.steps,
      isLoading: isLoading ?? this.isLoading,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

class JourneyController extends Notifier<JourneyState> {
  @override
  JourneyState build() {
    final repository = ref.watch(flightRepositoryProvider);
    _loadFromCache(repository);
    return JourneyState();
  }

  Future<void> _loadFromCache(FlightRepository repository) async {
    final cached = await repository.getCachedJourney();
    if (cached != null) {
      final flight = FlightInfo.fromJson(cached['flight']);
      final steps = (cached['steps'] as List)
          .map((s) => AirportStep.fromJson(s))
          .toList();
      
      final isFinished = steps.isNotEmpty && steps.every((s) => s.isCompleted);
      
      state = state.copyWith(flight: flight, steps: steps, isFinished: isFinished);
      repository.watchFlightStatus(flight.flightNumber).listen(_handleFlightUpdate);
    }
  }

  void resetJourney() {
    state = JourneyState();
  }

  Future<void> initJourney(String flightNumber, {String? departureCode, String? arrivalCode, String? departureName, String? arrivalName}) async {
    if (flightNumber.isEmpty) return;
    
    final repository = ref.read(flightRepositoryProvider);
    state = state.copyWith(isLoading: true, isFinished: false);
    
    try {
      FlightInfo flight;
      if (departureCode != null && arrivalCode != null) {
        // Résoudre le code IATA à partir du code pays ISO (ex: CI -> ABJ)
        final depIata = AirportLookup.getIataFromIso(departureCode);
        final arrIata = AirportLookup.getIataFromIso(arrivalCode);
        
        // Utiliser le nom du pays/ville s'il est fourni, sinon chercher dans la base
        final depCity = departureName ?? AirportLookup.getCity(departureCode);
        final arrCity = arrivalName ?? AirportLookup.getCity(arrivalCode);
        
        flight = FlightInfo(
          flightNumber: flightNumber.toUpperCase(),
          airline: _getAirlineName(flightNumber),
          departureAirport: depIata,
          departureCity: depCity,
          arrivalAirport: arrIata,
          arrivalCity: arrCity,
          scheduledDeparture: DateTime.now().add(const Duration(hours: 3)),
          departureGate: "F42",
          terminal: "2E",
        );
      } else {
        flight = await repository.getFlightDetails(flightNumber);
      }

      final steps = _generateInitialSteps(flight);
      
      state = state.copyWith(
        flight: flight,
        steps: steps,
        isLoading: false,
      );

      await repository.cacheJourney(flight, steps);
      await repository.addToHistory(flight, steps);
      ref.invalidate(historyProvider);
      
      repository.watchFlightStatus(flight.flightNumber).listen(_handleFlightUpdate);
      
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  String _getAirlineName(String flightNumber) {
    if (flightNumber.startsWith('AF')) return "Air France";
    if (flightNumber.startsWith('TU')) return "Tunisair";
    if (flightNumber.startsWith('ET')) return "Ethiopian Airlines";
    if (flightNumber.startsWith('HF')) return "Air Côte d'Ivoire";
    return "Airline";
  }

  // Permet de charger un vol depuis l'historique
  void loadFromHistory(Map<String, dynamic> historyItem) {
    final flight = FlightInfo.fromJson(historyItem['flight']);
    final steps = (historyItem['steps'] as List)
        .map((s) => AirportStep.fromJson(s))
        .toList();
    
    final isFinished = steps.isNotEmpty && steps.every((s) => s.isCompleted);
    
    state = state.copyWith(flight: flight, steps: steps, isFinished: isFinished);
    ref.read(flightRepositoryProvider).cacheJourney(flight, steps);
  }

  void _handleFlightUpdate(FlightUpdate update) {
    if (state.flight == null) return;

    final updatedFlight = FlightInfo(
      flightNumber: state.flight!.flightNumber,
      airline: state.flight!.airline,
      departureAirport: state.flight!.departureAirport,
      departureCity: state.flight!.departureCity,
      arrivalAirport: state.flight!.arrivalAirport,
      arrivalCity: state.flight!.arrivalCity,
      scheduledDeparture: state.flight!.scheduledDeparture,
      estimatedDeparture: update.newEstimatedDeparture ?? state.flight!.estimatedDeparture,
      departureGate: update.newGate ?? state.flight!.departureGate,
      status: update.newStatus,
    );

    state = state.copyWith(flight: updatedFlight);
    ref.read(flightRepositoryProvider).cacheJourney(updatedFlight, state.steps);
  }

  void completeStep(String stepId) {
    final newSteps = state.steps.map((s) => s.id == stepId ? s.copyWith(isCompleted: true) : s).toList();
    final isFinished = newSteps.isNotEmpty && newSteps.every((s) => s.isCompleted);
    
    state = state.copyWith(steps: newSteps, isFinished: isFinished);
    if (state.flight != null) {
      ref.read(flightRepositoryProvider).cacheJourney(state.flight!, newSteps);
      ref.read(flightRepositoryProvider).addToHistory(state.flight!, newSteps);
      ref.invalidate(historyProvider);
    }
  }

  List<AirportStep> _generateInitialSteps(FlightInfo flight) {
    final departureTime = flight.scheduledDeparture;
    
    return [
      AirportStep(
        id: "0",
        title: "Arrivée à l'aéroport",
        description: "Prévoyez d'être à l'aéroport 3 heures avant le décollage.",
        type: StepType.checkIn,
        estimatedTime: departureTime.subtract(const Duration(hours: 3)),
        durationMinutes: 15,
      ),
      AirportStep(
        id: "1",
        title: "Enregistrement",
        description: "Rendez-vous au Terminal ${flight.terminal ?? '1'}, Zone de check-in.",
        preparation: ["Passeport", "Numéro de réservation"],
        type: StepType.checkIn,
        estimatedTime: departureTime.subtract(const Duration(hours: 2, minutes: 45)),
        durationMinutes: 45,
      ),
      AirportStep(
        id: "2",
        title: "Contrôle de Sécurité",
        description: "Passage au filtre de sécurité.",
        preparation: ["Sortir les liquides", "Retirer l'ordinateur du sac"],
        tips: ["Gardez vos chaussures si elles n'ont pas de métal."],
        type: StepType.security,
        estimatedTime: departureTime.subtract(const Duration(hours: 2)),
        durationMinutes: 30,
      ),
      AirportStep(
        id: "3",
        title: "Embarquement",
        description: "Présentez-vous à la Porte ${flight.departureGate ?? 'TBD'}",
        type: StepType.boarding,
        estimatedTime: departureTime.subtract(const Duration(minutes: 45)),
        durationMinutes: 30,
      ),
    ];
  }
}

final journeyProvider = NotifierProvider<JourneyController, JourneyState>(() {
  return JourneyController();
});

final historyProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(flightRepositoryProvider);
  return repository.getHistory();
});
