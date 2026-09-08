import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:training_tracker/auth/data/auth_service.dart';

import '../domain/routine_exercise.dart';

class RoutineExerciseServiceException implements Exception {
  RoutineExerciseServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RoutineExerciseService {
  static const String baseUrl =
      'https://training-tracker-api-lugw.onrender.com';

  final _authService = AuthService();

  Future<RoutineExercise> createRoutineExercise({
    required String routineDayId,
    required String exerciseId,
    required int targetSets,
    required int targetReps,
    required double targetWeight,
    required int exerciseOrder,
    String? notes,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-exercise/$routineDayId');

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "exercise_id": exerciseId,
          "target_sets": targetSets,
          "target_reps": targetReps,
          "target_weight": targetWeight,
          "exercise_order": exerciseOrder,
          "notes": notes,
        }),
      );
    } catch (_) {
      throw RoutineExerciseServiceException(
        'No se pudo conectar con el servidor',
      );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return RoutineExercise.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw RoutineExerciseServiceException(
        'Error al crear el ejercicio (${response.statusCode})',
      );
    }
  }

  Future<RoutineExercise> updateRoutineExercise({
    required String routineExerciseId,
    required String exerciseId,
    required int targetSets,
    required int targetReps,
    required double targetWeight,
    required int exerciseOrder,
    String? notes,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-exercise/$routineExerciseId');

    late final http.Response response;
    try {
      response = await http.patch(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "exercise_id": exerciseId,
          "target_sets": targetSets,
          "target_reps": targetReps,
          "target_weight": targetWeight,
          "exercise_order": exerciseOrder,
          "notes": notes,
        }),
      );
    } catch (_) {
      throw RoutineExerciseServiceException(
        'No se pudo conectar con el servidor',
      );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return RoutineExercise.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw RoutineExerciseServiceException(
        'Error al actualizar el ejercicio (${response.statusCode})',
      );
    }
  }

  Future<List<RoutineExercise>> reorderRoutineExercise({
    required String routineDayId,
    required List<String> exercisesIds,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-exercise/$routineDayId/reorder');

    late final http.Response response;
    try {
      response = await http.patch(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'exercise_ids': exercisesIds}),
      );
    } catch (_) {
      throw RoutineExerciseServiceException(
        'No se pudo conectar con el servidor',
      );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((e) => RoutineExercise.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw RoutineExerciseServiceException(
        'Error al actualizar la rutina (${response.statusCode})',
      );
    }
  }

  Future<void> remove(String id) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-exercise/$id');

    late final http.Response response;
    try {
      response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );
    } catch (_) {
      throw RoutineExerciseServiceException(
        'No se pudo conectar con el servidor',
      );
    }

    if (response.statusCode == 200 || response.statusCode == 204) {
    } else {
      throw RoutineExerciseServiceException(
        'Error al eliminar el ejercicio (${response.statusCode})',
      );
    }
  }
}
