import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  AiMessage({required this.text, required this.isUser, required this.timestamp});
}

class AiService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? "";
  
  // Cache pour éviter de scanner les modèles à chaque requête
  static String? _cachedModelName;

  static Future<String> getResponse(String userQuestion, {String? destination, String? flightNumber}) async {
    try {
      // 1. Découverte ou utilisation du cache pour la rapidité
      final modelName = _cachedModelName ?? await _discoverBestModel();
      _cachedModelName = modelName;

      // 2. Appel ultra-rapide avec configuration optimisée
      final url = "https://generativelanguage.googleapis.com/v1beta/$modelName:generateContent?key=$_apiKey";
      
      final prompt = """
      Tu es un assistant voyage. Vol $flightNumber vers $destination. 
      Réponds DIRECTEMENT, sans préambule, en français.
      Question: $userQuestion
      """;
      
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [{"parts": [{"text": prompt}]}],
          "generationConfig": {
            "temperature": 0.4, // Réduit pour des réponses plus directes et rapides
            "maxOutputTokens": 400, // Limité pour la vitesse
          }
        }),
      ).timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'] ?? "Désolé, je ne parviens pas à répondre.";
      } else {
        // En cas d'erreur, on vide le cache pour forcer un nouveau scan au prochain essai
        _cachedModelName = null;
        return "Je rencontre une lenteur réseau. Pouvez-vous réessayer ?";
      }
    } catch (e) {
      _cachedModelName = null;
      return "Connexion interrompue. Je suis prêt à réessayer.";
    }
  }

  static Future<String> _discoverBestModel() async {
    try {
      final listResponse = await http.get(
        Uri.parse("https://generativelanguage.googleapis.com/v1beta/models?key=$_apiKey")
      ).timeout(const Duration(seconds: 3));

      if (listResponse.statusCode == 200) {
        final modelsData = jsonDecode(listResponse.body);
        final List models = modelsData['models'] ?? [];
        
        // On cherche Gemini 1.5 Flash en priorité pour la vitesse
        for (var m in models) {
          if (m['name'].contains('gemini-1.5-flash')) return m['name'];
        }
        // Sinon n'importe quel modèle qui génère du contenu
        for (var m in models) {
          if ((m['supportedGenerationMethods'] as List).contains('generateContent')) return m['name'];
        }
      }
    } catch (_) {}
    return "models/gemini-1.5-flash"; // Fallback par défaut
  }
}
