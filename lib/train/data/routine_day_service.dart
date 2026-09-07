import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:training_tracker/auth/data/auth_service.dart';
import 'package:training_tracker/train/data/routine_exercise_service.dart';
import 'package:training_tracker/train/domain/routine_day.dart';

class RoutineDayServiceException implements Exception {
  RoutineDayServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RoutineDayService {
  static const String baseUrl =
      'https://training-tracker-api-lugw.onrender.com';

  final _authService = AuthService();
  final _routineExerciseService = RoutineExerciseService();

  Future<RoutineDay> createRoutineDay({
    required String routineId,
    required String name,
    required int dayOrder,
    required Map<String, dynamic> routineDay,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-day/$routineId');

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'day_order': dayOrder}),
      );
    } catch (_) {
      throw RoutineDayServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final routineDayId = decoded['id'] as String;

      for (int i = 0; i < routineDay["exercises"].length; i++) {
        if (routineDay["exercises"][i]["id"] == null) {
          _routineExerciseService.createRoutineExercise(
            routineDayId: routineDayId,
            exerciseId: routineDay["exercises"][i]["exercise_id"],
            targetSets: routineDay["exercises"][i]["target_sets"],
            targetReps: routineDay["exercises"][i]["target_reps"],
            targetWeight: (routineDay["exercises"][i]["target_weight"] as num)
                .toDouble(),
            exerciseOrder: i + 1,
          );
        }
      }

      return RoutineDay.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw RoutineDayServiceException(
        'Error al crear la rutina (${response.statusCode})',
      );
    }
  }

  Future<RoutineDay> updateRoutineDay({
    required String routineDayId,
    required Map<String, dynamic> routineDay,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-day/$routineDayId');

    late final http.Response response;
    try {
      response = await http.patch(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': routineDay["name"],
          'day_order': routineDay["day_order"],
        }),
      );
    } catch (_) {
      throw RoutineDayServiceException('No se pudo conectar con el servidor');
    }

    final List<String> reorderExercises = [];
    for (var routineExercise in routineDay["exercises"]) {
      if (routineExercise['id'] != null) {
        reorderExercises.add(routineExercise['id']);
      }
    }

    await _routineExerciseService.reorderRoutineExercise(
      routineDayId: routineDayId,
      exercisesIds: reorderExercises,
    );

    for (int i = 0; i < routineDay["exercises"].length; i++) {
      if (routineDay["exercises"][i]["id"] == null) {
        _routineExerciseService.createRoutineExercise(
          routineDayId: routineDayId,
          exerciseId: routineDay["exercises"][i]["exercise_id"],
          targetSets: routineDay["exercises"][i]["target_sets"],
          targetReps: routineDay["exercises"][i]["target_reps"],
          targetWeight: (routineDay["exercises"][i]["target_weight"] as num)
              .toDouble(),
          exerciseOrder: i + 1,
        );
      } else {
        _routineExerciseService.updateRoutineExercise(
          routineExerciseId: routineDay["exercises"][i]["id"],
          exerciseId: routineDay["exercises"][i]["exercise_id"],
          targetSets: routineDay["exercises"][i]["target_sets"],
          targetReps: routineDay["exercises"][i]["target_reps"],
          targetWeight: (routineDay["exercises"][i]["target_weight"] as num)
              .toDouble(),
          exerciseOrder: i + 1,
        );
      }
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return RoutineDay.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw RoutineDayServiceException(
        'Error al actualizar la rutina (${response.statusCode})',
      );
    }
  }

  Future<List<RoutineDay>> reorderRoutineDay({
    required String routineId,
    required List<String> daysId,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-day/$routineId/reorder');

    late final http.Response response;
    try {
      response = await http.patch(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'day_ids': daysId}),
      );
    } catch (_) {
      throw RoutineDayServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((e) => RoutineDay.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw RoutineDayServiceException(
        'Error al actualizar la rutina (${response.statusCode})',
      );
    }
  }

  Future<void> remove(String id) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine-day/$id');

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
      throw RoutineDayServiceException('No se pudo conectar con el servidor');
    }
  }
}
