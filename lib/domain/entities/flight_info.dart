import 'package:flutter/foundation.dart';

/// Statut du vol (retardé, à l'heure, annulé, etc.).
enum FlightStatus {
  onTime,
  delayed,
  cancelled,
  departed,
  landed,
}

/// Information globale sur le vol.
@immutable
class FlightInfo {
  final String flightNumber;
  final String airline;
  final String departureAirport;
  final String departureCity;
  final String arrivalAirport;
  final String arrivalCity;
  final DateTime scheduledDeparture;
  final DateTime? estimatedDeparture;
  final String? departureGate;
  final String? terminal;
  final FlightStatus status;

  const FlightInfo({
    required this.flightNumber,
    required this.airline,
    required this.departureAirport,
    required this.departureCity,
    required this.arrivalAirport,
    required this.arrivalCity,
    required this.scheduledDeparture,
    this.estimatedDeparture,
    this.departureGate,
    this.terminal,
    this.status = FlightStatus.onTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'flightNumber': flightNumber,
      'airline': airline,
      'departureAirport': departureAirport,
      'departureCity': departureCity,
      'arrivalAirport': arrivalAirport,
      'arrivalCity': arrivalCity,
      'scheduledDeparture': scheduledDeparture.toIso8601String(),
      'estimatedDeparture': estimatedDeparture?.toIso8601String(),
      'departureGate': departureGate,
      'terminal': terminal,
      'status': status.index,
    };
  }

  factory FlightInfo.fromJson(Map<String, dynamic> json) {
    return FlightInfo(
      flightNumber: json['flightNumber'],
      airline: json['airline'],
      departureAirport: json['departureAirport'],
      departureCity: json['departureCity'] ?? "",
      arrivalAirport: json['arrivalAirport'],
      arrivalCity: json['arrivalCity'] ?? "",
      scheduledDeparture: DateTime.parse(json['scheduledDeparture']),
      estimatedDeparture: json['estimatedDeparture'] != null ? DateTime.parse(json['estimatedDeparture']) : null,
      departureGate: json['departureGate'],
      terminal: json['terminal'],
      status: FlightStatus.values[json['status']],
    );
  }
}

/// Représente une mise à jour reçue en temps réel.
class FlightUpdate {
  final String flightNumber;
  final DateTime? newEstimatedDeparture;
  final String? newGate;
  final FlightStatus newStatus;

  const FlightUpdate({
    required this.flightNumber,
    this.newEstimatedDeparture,
    this.newGate,
    required this.newStatus,
  });
}
