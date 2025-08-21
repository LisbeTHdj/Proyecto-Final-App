import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiProvider with ChangeNotifier {
  static const String _baseUrl = 'https://adamix.net/medioambiente';
  
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  Future<List<dynamic>> getServices() async {
    return await _makeGetRequest('servicios');
  }

  Future<List<dynamic>> getNews() async {
    return await _makeGetRequest('noticias');
  }

  Future<List<dynamic>> getVideos() async {
    return await _makeGetRequest('videos');
  }

  // Método actualizado para soportar filtros de áreas protegidas
  Future<List<dynamic>> getProtectedAreas({String? tipo, String? busqueda}) async {
    try {
      _setLoading(true);
      _setError(null);

      // Construir la URL con parámetros de consulta
      String url = '$_baseUrl/areas_protegidas';
      List<String> queryParams = [];
      
      if (tipo != null && tipo.isNotEmpty) {
        queryParams.add('tipo=${Uri.encodeComponent(tipo)}');
      }
      
      if (busqueda != null && busqueda.isNotEmpty) {
        queryParams.add('busqueda=${Uri.encodeComponent(busqueda)}');
      }
      
      if (queryParams.isNotEmpty) {
        url += '?' + queryParams.join('&');
      }

      print('Consultando áreas protegidas: $url'); // Debug

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}'); // Debug
      print('Response body: ${response.body}'); // Debug

      if (response.statusCode == 200) {
        try {
          final data = json.decode(response.body);
          
          // Verificar si la respuesta es directamente un array
          if (data is List) {
            print('Áreas protegidas encontradas: ${data.length}'); // Debug
            return List<dynamic>.from(data);
          }
          // O si tiene una estructura con datos
          else if (data is Map && data['data'] != null) {
            print('Áreas protegidas encontradas: ${data['data'].length}'); // Debug
            return List<dynamic>.from(data['data']);
          }
          // O estructura similar
          else if (data is Map && data['datos'] != null) {
            print('Áreas protegidas encontradas: ${data['datos'].length}'); // Debug
            return List<dynamic>.from(data['datos']);
          }
          else {
            print('Estructura de respuesta no reconocida'); // Debug
            return [];
          }
        } catch (e) {
          _setError('Error al procesar respuesta de áreas protegidas: $e');
          print('Error procesando respuesta: $e'); // Debug
          return [];
        }
      } else {
        _setError('Error al cargar áreas protegidas: ${response.statusCode}');
        print('Error HTTP: ${response.statusCode}'); // Debug
        return [];
      }
    } catch (e) {
      _setError('Error de conexión al cargar áreas protegidas: $e');
      print('Error de conexión: $e'); // Debug
      return [];
    } finally {
      _setLoading(false);
    }
  }

  Future<List<dynamic>> getEnvironmentalMeasures() async {
    return await _makeGetRequest('medidas');
  }

  Future<List<dynamic>> getTeam() async {
    return await _makeGetRequest('equipo');
  }

  Future<List<dynamic>> getRegulations(String token) async {
    return await _makeGetRequest('normativas', token: token);
  }

  Future<List<dynamic>> getMyReports(String token) async {
    return await _makeGetRequest('reportes', token: token);
  }

  Future<Map<String, dynamic>> reportDamage(Map<String, String> reportData, String token) async {
    try {
      _setLoading(true);
      _setError(null);

      final response = await http.post(
        Uri.parse('$_baseUrl/reportes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(reportData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': 'Reporte enviado exitosamente'
        };
      } else {
        _setError('Error al enviar reporte: ${response.statusCode}');
        return {'success': false, 'message': 'Error al enviar reporte'};
      }
    } catch (e) {
      _setError('Error: $e');
      return {'success': false, 'message': 'Error: $e'};
    } finally {
      _setLoading(false);
    }
  }

  Future<List<dynamic>> _makeGetRequest(String endpoint, {String? token}) async {
    try {
      _setLoading(true);
      _setError(null);

      final uri = Uri.parse('$_baseUrl/$endpoint');
      
      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };
      
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        try {
          final data = json.decode(response.body);
          
          // Verificar si la respuesta es directamente un array
          if (data is List) {
            return List<dynamic>.from(data);
          }
          // O si tiene una estructura con datos
          else if (data is Map && data['data'] != null) {
            return List<dynamic>.from(data['data']);
          }
          // O estructura similar
          else if (data is Map && data['datos'] != null) {
            return List<dynamic>.from(data['datos']);
          }
          else {
            return [];
          }
        } catch (e) {
          _setError('Error al procesar respuesta: $e');
          return [];
        }
      } else {
        _setError('Error de conexión: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      _setError('Error de red: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }
}