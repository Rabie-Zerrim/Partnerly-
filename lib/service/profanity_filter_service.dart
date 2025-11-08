import 'dart:convert';
import 'package:http/http.dart' as http;

class ProfanityFilterService {
  static const String _baseUrl = 'https://profanity-filter-by-api-ninjas.p.rapidapi.com/v1/profanityfilter';
  static const String _apiKey = 'e8bedf2dc8msh78abcc160e8a077p15c6a5jsnf8d449d7ebb2'; // Replace with your actual API key
  static const String _apiHost = 'profanity-filter-by-api-ninjas.p.rapidapi.com';

  /// Checks if the text contains profanity
  /// Returns true if profanity is detected, false otherwise
  static Future<ProfanityCheckResult> checkProfanity(String text) async {
    if (text.isEmpty) {
      return ProfanityCheckResult(
        hasProfanity: false,
        originalText: text,
        censoredText: text,
      );
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?text=${Uri.encodeComponent(text)}'),
        headers: {
          'X-RapidAPI-Key': _apiKey,
          'X-RapidAPI-Host': _apiHost,
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // API returns: {"original": "text", "censored": "text", "has_profanity": true/false}
        return ProfanityCheckResult(
          hasProfanity: data['has_profanity'] ?? false,
          originalText: data['original'] ?? text,
          censoredText: data['censored'] ?? text,
        );
      } else {
        print('Profanity check failed with status: ${response.statusCode}');
        // On error, allow the text through
        return ProfanityCheckResult(
          hasProfanity: false,
          originalText: text,
          censoredText: text,
          error: 'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Profanity check error: $e');
      // On error, allow the text through
      return ProfanityCheckResult(
        hasProfanity: false,
        originalText: text,
        censoredText: text,
        error: e.toString(),
      );
    }
  }
}

class ProfanityCheckResult {
  final bool hasProfanity;
  final String originalText;
  final String censoredText;
  final String? error;

  ProfanityCheckResult({
    required this.hasProfanity,
    required this.originalText,
    required this.censoredText,
    this.error,
  });
}
