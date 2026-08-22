import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class AuthService {
  static const String baseUrl =
      'https://training-tracker-api-lugw.onrender.com';

  static const String _tokenKey = 'cambia-esto-por-una-clave-secreta-larga';

  /// Hace login contra el backend y guarda el token si es exitoso.
  Future<void> login({required String email, required String password}) async {
    final uri = Uri.parse('$baseUrl/auth/login');

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
    } catch (_) {
      throw AuthException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      final token = data['access_token'] as String?;

      if (token == null) {
        throw AuthException('Respuesta inválida del servidor');
      }

      await _saveToken(token);
    } else if (response.statusCode == 401) {
      throw AuthException('Correo o contraseña incorrectos');
    } else {
      throw AuthException('Error del servidor (${response.statusCode})');
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
