import 'dart:convert';
import 'package:http/http.dart' as http;

class UniversitiesService {
  // URLs y keys para la API de JSONBin
  static const String _jsonBinUrl =
      'https://api.jsonbin.io/v3/b/TU_BIN_ID_UNIVERSIDADES';
  static const String _apiKey =
      r'$2a$10$SDLcpePVXlVO3uMVQWKYDuKJrOBd7wJ3jfD6C8/K13J2dB1xayUMu';

  // Cache para almacenar universidades y evitar peticiones repetidas
  static List<String> _cachedUniversities = [];
  static DateTime _lastFetch = DateTime(0);

  /// Obtiene sugerencias de universidades basadas en texto de búsqueda
  static Future<List<String>> getUniversitySuggestions(String query) async {
    try {
      // Recarga datos si el cache está vacío o tiene más de 24 horas
      if (_cachedUniversities.isEmpty ||
          DateTime.now().difference(_lastFetch).inHours > 24) {
        await _loadUniversitiesFromAPI();
      }

      // Si no hay query, retorna primeras 8 universidades
      if (query.isEmpty) {
        return _cachedUniversities.take(8).toList();
      }

      // Filtra universidades que coincidan con la query (case insensitive)
      final suggestions = _cachedUniversities
          .where((university) =>
              university.toLowerCase().contains(query.toLowerCase()))
          .take(8) // Limita a 8 resultados
          .toList();

      return suggestions;
    } catch (e) {
      // En caso de error, usa lista de respaldo
      print('Error obteniendo sugerencias de universidades: $e');
      return _getFallbackUniversities(query);
    }
  }

  /// Carga la lista de universidades desde la API externa
  static Future<void> _loadUniversitiesFromAPI() async {
    try {
      final response = await http.get(
        Uri.parse(_jsonBinUrl),
        headers: {
          'X-Master-Key': _apiKey, // Header de autenticación
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final record = data['record']; // Extrae el objeto record

        // Verifica estructura de datos y actualiza cache
        if (record != null && record['universities'] != null) {
          _cachedUniversities = List<String>.from(record['universities']);
          _lastFetch = DateTime.now();
          print(
              '✅ Universidades cargadas desde API: ${_cachedUniversities.length}');
        } else {
          print('❌ Estructura de datos inválida');
          _cachedUniversities = _getFallbackUniversities('');
        }
      } else {
        print('❌ Error HTTP: ${response.statusCode}');
        _cachedUniversities = _getFallbackUniversities('');
      }
    } catch (e) {
      print('❌ Error cargando universidades: $e');
      _cachedUniversities = _getFallbackUniversities('');
    }
  }

  /// Lista de respaldo en caso de fallo de API
  static List<String> _getFallbackUniversities(String query) {
    final List<String> fallbackUniversities = [
      'Universidad Nacional Autónoma de México (UNAM)',
      'Instituto Politécnico Nacional (IPN)',
      'Universidad Autónoma Metropolitana (UAM)',
      'Instituto Tecnológico de Estudios Superiores de Monterrey (ITESM)',
      'Universidad Iberoamericana (UIA)',
      'Universidad Anáhuac',
      'Universidad del Valle de México (UVM)',
      'Universidad La Salle',
      'Universidad Panamericana (UP)',
      'Universidad Autónoma de Nuevo León (UANL)',
      'Universidad de Guadalajara (UDG)',
      'Universidad Autónoma de Puebla (BUAP)',
      'Universidad Veracruzana (UV)',
      'Universidad Autónoma de Yucatán (UADY)',
      'Harvard University',
      'Universidad Tecnológica del Valle del Mezquital (UTVM)',
      'Massachusetts Institute of Technology (MIT)',
      'University of California, Berkeley',
      'University of Cambridge',
      'University of Oxford',
      'California Institute of Technology (Caltech)',
      'Princeton University',
      'Yale University',
      'Columbia University',
      'University of Chicago',
      'University of Toronto',
      'University of Melbourne',
      'University of Tokyo',
      'National University of Singapore (NUS)',
      'University of Hong Kong (HKU)',
      'University of British Columbia (UBC)',
      'University of Sydney',
      'University of Edinburgh',
      'University of Manchester',
      'University of Queensland',
      'University of New South Wales (UNSW)',
      'University of Amsterdam',
      'University of Copenhagen',
      'University of Zurich',
      'University of Helsinki',
      'University of Cape Town',
      'University of São Paulo (USP)',
      'University of Buenos Aires (UBA)',
    ];

    // Retorna todas o filtradas según la query
    if (query.isEmpty) {
      return fallbackUniversities.take(8).toList();
    }

    return fallbackUniversities
        .where((university) =>
            university.toLowerCase().contains(query.toLowerCase()))
        .take(8)
        .toList();
  }
}
