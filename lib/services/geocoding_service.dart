import 'dart:convert';
import 'package:http/http.dart' as http;

class GeocodingService {
  // URL de la API de Google Maps
  static const String _baseUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';
  // API Key - IMPORTANTE: Mover a variables de entorno en producción
  static const String _apiKey = 'AIzaSyA3nsgA_U7cFFpV6uJCNvCU65_qQxD2wWE';

  /// Convierte dirección a coordenadas (geocodificación)
  static Future<Map<String, dynamic>?> getCoordinates(String address) async {
    try {
      // Construye URL con la dirección codificada
      final url = Uri.parse(
        '$_baseUrl?address=${Uri.encodeComponent(address)}&key=$_apiKey',
      );

      // Hace petición HTTP
      final response = await http.get(url);

      // Si la respuesta es exitosa
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Verifica si la API retornó resultados válidos
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          // Extrae la ubicación del primer resultado
          final location = data['results'][0]['geometry']['location'];
          final formattedAddress = data['results'][0]['formatted_address'];
          final addressComponents = data['results'][0]['address_components'];

          // Busca ciudad y país en los componentes de la dirección
          String city = '';
          String country = '';

          for (var component in addressComponents) {
            final types = List<String>.from(component['types']);
            // 'locality' representa la ciudad
            if (types.contains('locality')) {
              city = component['long_name'];
            }
            // 'country' representa el país
            else if (types.contains('country')) {
              country = component['long_name'];
            }
          }

          // Retorna todos los datos de ubicación
          return {
            'lat': (location['lat'] as num).toDouble(),
            'lng': (location['lng'] as num).toDouble(),
            'formatted_address': formattedAddress,
            'city': city,
            'country': country,
          };
        } else {
          // Log de errores de la API
          print(
              'Error de API Geocoding: ${data['status']} - ${data['error_message'] ?? 'Sin mensaje'}');
        }
      } else {
        // Log de errores HTTP
        print('Error HTTP: ${response.statusCode}');
      }
      return null;
    } catch (e) {
      // Manejo de excepciones generales
      print('Error en geocodificación: $e');
      return null;
    }
  }

  /// Convierte coordenadas a dirección (geocodificación inversa)
  static Future<String?> getFormattedAddress(double lat, double lng) async {
    try {
      // Construye URL con latitud y longitud
      final url = Uri.parse('$_baseUrl?latlng=$lat,$lng&key=$_apiKey');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Retorna la primera dirección formateada encontrada
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          return data['results'][0]['formatted_address'];
        }
      }
      return null;
    } catch (e) {
      print('Error en geocodificación inversa: $e');
      return null;
    }
  }

  /// Genera URL para imagen de mapa estático con marcador
  static String getStaticMapUrl(double lat, double lng,
      {int width = 300, int height = 200}) {
    return 'https://maps.googleapis.com/maps/api/staticmap?'
        'center=$lat,$lng' // Centro del mapa
        '&zoom=13' // Nivel de zoom
        '&size=${width}x$height' // Tamaño de la imagen
        '&maptype=roadmap' // Tipo de mapa
        '&markers=color:red%7Clabel:L%7C$lat,$lng' // Marcador rojo
        '&key=$_apiKey'; // API Key
  }
}
