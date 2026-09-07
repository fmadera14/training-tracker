import 'dart:convert';

import 'package:training_tracker/train/domain/exercise.dart';
import 'package:http/http.dart' as http;

import '../../auth/data/auth_service.dart';

class ExerciseServiceException implements Exception {
  ExerciseServiceException(this.message);
  final String message;
}

class ExerciseService {
  static const String baseUrl =
      'https://training-tracker-api-lugw.onrender.com';

  final _authService = AuthService();

  Future<List<Exercise>> getExercises() async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/exercise/');

    late final http.Response response;
    try {
      response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );
    } catch (_) {
      throw ExerciseServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((r) => Exercise.fromJson(r as Map<String, dynamic>))
          .toList();
    } else {
      throw ExerciseServiceException(
        'Error al cargar ejercicios (${response.statusCode})',
      );
    }
  }
}
