import 'dart:convert';
import 'package:http/http.dart' as http;

class SkillsService {
  // Configuración de la API de JSONBin
  static const String _jsonBinUrl = 'https://api.jsonbin.io/v3/b/TU_BIN_ID';
  static const String _apiKey =
      r'$2a$10$SDLcpePVXlVO3uMVQWKYDuKJrOBd7wJ3jfD6C8/K13J2dB1xayUMu';

  // Sistema de cache para habilidades
  static List<String> _cachedSkills = [];
  static DateTime _lastFetch = DateTime(0);

  /// Obtiene sugerencias de habilidades basadas en texto de búsqueda
  static Future<List<String>> getSkillSuggestions(String query) async {
    try {
      // Recarga datos si el cache está vacío o es muy antiguo
      if (_cachedSkills.isEmpty ||
          DateTime.now().difference(_lastFetch).inHours > 24) {
        await _loadSkillsFromAPI();
      }

      // Retorna primeras 10 habilidades si no hay query
      if (query.isEmpty) {
        return _cachedSkills.take(10).toList();
      }

      // Filtra habilidades que coincidan con la query
      final suggestions = _cachedSkills
          .where((skill) => skill.toLowerCase().contains(query.toLowerCase()))
          .take(10) // Límite de 10 resultados
          .toList();

      return suggestions;
    } catch (e) {
      // Fallback en caso de error
      print('Error obteniendo sugerencias: $e');
      return _getFallbackSkills(query);
    }
  }

  /// Valida si una habilidad existe en la lista oficial
  static Future<bool> validateSkill(String skill) async {
    try {
      // Asegura que el cache esté cargado
      if (_cachedSkills.isEmpty) {
        await _loadSkillsFromAPI();
      }

      // Busca coincidencia exacta (case insensitive)
      return _cachedSkills.any((s) => s.toLowerCase() == skill.toLowerCase());
    } catch (e) {
      print('Error validando habilidad: $e');
      // Fallback a lista local
      return _getFallbackSkills('')
          .any((s) => s.toLowerCase() == skill.toLowerCase());
    }
  }

  /// Carga habilidades desde la API externa
  static Future<void> _loadSkillsFromAPI() async {
    try {
      final response = await http.get(
        Uri.parse(_jsonBinUrl),
        headers: {
          'X-Master-Key': _apiKey, // Autenticación con API key
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final record = data['record'];

        // Procesa respuesta y actualiza cache
        if (record != null && record['skills'] != null) {
          _cachedSkills = List<String>.from(record['skills']);
          _lastFetch = DateTime.now();
          print('✅ Habilidades cargadas desde API: ${_cachedSkills.length}');
        } else {
          print('❌ Estructura de datos inválida');
          _cachedSkills = _getFallbackSkills('');
        }
      } else {
        print('❌ Error HTTP: ${response.statusCode}');
        _cachedSkills = _getFallbackSkills('');
      }
    } catch (e) {
      print('❌ Error cargando habilidades: $e');
      _cachedSkills = _getFallbackSkills('');
    }
  }

  /// Lista de respaldo con habilidades comunes
  static List<String> _getFallbackSkills(String query) {
    final List<String> fallbackSkills = [
      'Flutter',
      'Dart',
      'React Native',
      'JavaScript',
      'TypeScript',
      'Python',
      'Java',
      'Kotlin',
      'Swift',
      'React',
      'Angular',
      'Vue.js',
      'Node.js',
      'Express.js',
      'MongoDB',
      'PostgreSQL',
      'MySQL',
      'Firebase',
      'AWS',
      'Docker',
      'Kubernetes',
      'Git',
      'GitHub',
      'GitLab',
      'CI/CD',
      'Agile',
      'Scrum',
      'Machine Learning',
      'Artificial Intelligence',
      'Data Science',
      'UI/UX Design',
      'Figma',
      'Adobe Creative Suite',
      'Project Management',
      'Leadership',
      'Communication',
      'Problem Solving',
      'Teamwork',
      'Analytical Thinking',
      'Creativity'
    ];

    // Retorna todas o filtradas según query
    if (query.isEmpty) {
      return fallbackSkills.take(10).toList();
    }

    return fallbackSkills
        .where((skill) => skill.toLowerCase().contains(query.toLowerCase()))
        .take(10)
        .toList();
  }

  /// Fuerza recarga del cache desde la API
  static Future<void> refreshSkills() async {
    _cachedSkills.clear();
    _lastFetch = DateTime(0);
    await _loadSkillsFromAPI();
  }
}
