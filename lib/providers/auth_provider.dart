import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthProvider with ChangeNotifier {
  static const String _baseUrl = 'https://adamix.net/medioambiente';
  
  bool _isLoggedIn = false;
  String? _userToken;
  String? _userEmail;
  String? _userName;

  bool get isLoggedIn => _isLoggedIn;
  String? get userToken => _userToken;
  String? get userEmail => _userEmail;
  String? get userName => _userName;

  AuthProvider() {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _userToken = prefs.getString('user_token');
    _userEmail = prefs.getString('user_email');
    _userName = prefs.getString('user_name');
    _isLoggedIn = _userToken != null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('Intentando login con: $email'); // Debug
      
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Login response status: ${response.statusCode}'); // Debug
      print('Login response body: ${response.body}'); // Debug

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['token'] != null) {
          _userToken = data['token'];
          _userEmail = email;
          _userName = data['name'] ?? data['nombre'] ?? data['user']?['nombre'];
          _isLoggedIn = true;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_token', _userToken!);
          await prefs.setString('user_email', _userEmail!);
          if (_userName != null) {
            await prefs.setString('user_name', _userName!);
          }

          notifyListeners();
          return {'success': true, 'message': 'Login exitoso'};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Token no recibido'};
        }
      } else {
        return {
          'success': false, 
          'message': data['message'] ?? 'Credenciales incorrectas',
          'errors': data['errors'] ?? {}
        };
      }
    } catch (e) {
      print('Error en login: $e'); // Debug
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      // Usar EXACTAMENTE el formato de la documentación
      final registerData = {
        "cedula": userData['cedula']?.toString() ?? '',
        "nombre": userData['nombre']?.toString() ?? '',
        "apellido": userData['apellido']?.toString() ?? '',
        "correo": userData['correo']?.toString() ?? '',
        "password": userData['password']?.toString() ?? '',
        "telefono": userData['telefono']?.toString() ?? '',
        "matricula": userData['matricula']?.toString() ?? '',
      };
      
      print('Datos exactos para API: $registerData');
      
      // Verificar que ningún campo esté vacío
      bool hasEmptyFields = registerData.values.any((value) => value.isEmpty);
      if (hasEmptyFields) {
        print('ERROR: Hay campos vacíos en los datos');
        registerData.forEach((key, value) {
          if (value.isEmpty) print('Campo vacío: $key');
        });
        return {
          'success': false,
          'message': 'Todos los campos son requeridos',
          'errors': {}
        };
      }
      
      final jsonBody = json.encode(registerData);
      print('JSON body que se enviará: $jsonBody');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'charset': 'utf-8',
        },
        body: jsonBody,
        encoding: Encoding.getByName('utf-8'),
      );

      print('Response status: ${response.statusCode}');
      print('Response headers: ${response.headers}');
      print('Response body: ${response.body}');

      Map<String, dynamic> responseData;
      try {
        responseData = json.decode(response.body);
      } catch (e) {
        print('Error parseando JSON response: $e');
        responseData = {'error': 'Respuesta no válida del servidor'};
      }

      if (response.statusCode == 201) {
        // Registro exitoso
        if (responseData.containsKey('token')) {
          _userToken = responseData['token'];
          _userEmail = userData['correo'];
          _userName = userData['nombre'];
          _isLoggedIn = true;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_token', _userToken!);
          await prefs.setString('user_email', _userEmail!);
          await prefs.setString('user_name', _userName!);

          notifyListeners();
        }
        
        return {
          'success': true,
          'message': 'Usuario registrado exitosamente',
          'data': responseData
        };
      } else if (response.statusCode == 400) {
        // Solicitud incorrecta
        return {
          'success': false,
          'message': responseData['error'] ?? 'Solicitud incorrecta - revisa los datos',
          'errors': {}
        };
      } else if (response.statusCode == 409) {
        // Conflicto - usuario ya existe
        return {
          'success': false,
          'message': responseData['error'] ?? 'El usuario ya existe',
          'errors': {}
        };
      } else {
        // Otros errores
        return {
          'success': false,
          'message': responseData['error'] ?? 'Error desconocido',
          'errors': {}
        };
      }

    } catch (e) {
      print('Exception en register: $e');
      return {
        'success': false,
        'message': 'Error de conexión: $e',
        'errors': {}
      };
    }
  }

  // Método específico para voluntarios (puede usar diferente endpoint)
  Future<Map<String, dynamic>> registerVolunteer(Map<String, dynamic> userData) async {
    try {
      // Para voluntarios, usar los campos básicos
      final volunteerData = {
        'cedula': userData['cedula']?.toString() ?? '',
        'nombre': userData['nombre']?.toString() ?? '',
        'apellido': userData['apellido']?.toString() ?? '',
        'correo': userData['correo']?.toString() ?? '',
        'password': userData['password']?.toString() ?? '',
        'telefono': userData['telefono']?.toString() ?? '',
      };
      
      print('Datos para /voluntarios: $volunteerData'); // Debug
      
      final response = await http.post(
        Uri.parse('$_baseUrl/voluntarios'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(volunteerData),
      );

      print('Volunteer response status: ${response.statusCode}'); // Debug
      print('Volunteer response body: ${response.body}'); // Debug

      Map<String, dynamic> data;
      try {
        data = json.decode(response.body);
      } catch (e) {
        print('Error parseando JSON voluntarios: $e');
        data = {'error': 'Respuesta no válida del servidor'};
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Solicitud de voluntario enviada exitosamente',
          'data': data
        };
      } else {
        return {
          'success': false,
          'message': data['error'] ?? data['message'] ?? 'Error en el registro de voluntario',
          'errors': data['errors'] ?? {}
        };
      }
    } catch (e) {
      print('Error en registerVolunteer: $e'); // Debug
      return {
        'success': false,
        'message': 'Error de conexión: $e',
        'errors': {}
      };
    }
  }

  Future<Map<String, dynamic>> changePassword(String newPassword) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/usuarios'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_userToken',
          'Accept': 'application/json',
        },
        body: json.encode({
          'password': newPassword,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Contraseña actualizada exitosamente'
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al cambiar contraseña'
        };
      }
    } catch (e) {
      print('Error en changePassword: $e'); // Debug
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userToken = null;
    _userEmail = null;
    _userName = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_token');
    await prefs.remove('user_email');
    await prefs.remove('user_name');

    notifyListeners();
  }
}