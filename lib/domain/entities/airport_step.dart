import 'package:flutter/foundation.dart';

/// Représente le type d'étape dans le parcours aéroportuaire.
enum StepType {
  checkIn,
  security,
  customs,
  immigration,
  dutyFree,
  boarding,
  inFlight,
}

/// Entité métier représentant une étape du parcours utilisateur.
@immutable
class AirportStep {
  final String id;
  final String title;
  final String description;
  
  /// Éléments à préparer (ex: sortir l'ordinateur, préparer le passeport).
  final List<String> preparation;
  
  /// Conseils contextuels pour optimiser le passage.
  final List<String> tips;
  
  final StepType type;
  final bool isCompleted;
  
  /// Heure estimée pour débuter cette étape.
  final DateTime? estimatedTime;

  /// Durée estimée en minutes pour cette étape.
  final int? durationMinutes;

  const AirportStep({
    required this.id,
    required this.title,
    required this.description,
    this.preparation = const [],
    this.tips = const [],
    required this.type,
    this.isCompleted = false,
    this.estimatedTime,
    this.durationMinutes,
  });

  /// Crée une copie de l'étape avec des champs modifiés.
  AirportStep copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? preparation,
    List<String>? tips,
    StepType? type,
    bool? isCompleted,
    DateTime? estimatedTime,
    int? durationMinutes,
  }) {
    return AirportStep(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      preparation: preparation ?? this.preparation,
      tips: tips ?? this.tips,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'preparation': preparation,
      'tips': tips,
      'type': type.index,
      'isCompleted': isCompleted,
      'estimatedTime': estimatedTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
    };
  }

  factory AirportStep.fromJson(Map<String, dynamic> json) {
    return AirportStep(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      preparation: List<String>.from(json['preparation'] ?? []),
      tips: List<String>.from(json['tips'] ?? []),
      type: StepType.values[json['type']],
      isCompleted: json['isCompleted'] ?? false,
      estimatedTime: json['estimatedTime'] != null ? DateTime.parse(json['estimatedTime']) : null,
      durationMinutes: json['durationMinutes'],
    );
  }
}
