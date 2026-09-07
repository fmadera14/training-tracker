import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:training_tracker/auth/data/auth_service.dart';
import 'package:training_tracker/train/data/routine_day_service.dart';
import '../domain/routine.dart';

class RoutineServiceException implements Exception {
  RoutineServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RoutineService {
  static const String baseUrl =
      'https://training-tracker-api-lugw.onrender.com';

  final _authService = AuthService();
  final _routineDayService = RoutineDayService();

  Future<List<Routine>> getRoutines() async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine/');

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
      throw RoutineServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((r) => Routine.fromJson(r as Map<String, dynamic>))
          .toList();
    } else {
      throw RoutineServiceException(
        'Error al cargar rutinas (${response.statusCode})',
      );
    }
  }

  Future<Routine> createRoutine({
    required String name,
    String? description,
  }) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine/');

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'description': description}),
      );
    } catch (_) {
      throw RoutineServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Routine.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw RoutineServiceException(
        'Error al crear la rutina (${response.statusCode})',
      );
    }
  }

  Future<void> updateRoutine(Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final routineUri = Uri.parse('$baseUrl/routine/${payload["id"]}');

    late final http.Response response;
    // update routine
    try {
      response = await http.patch(
        routineUri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': payload["name"],
          'description': payload["description"],
        }),
      );
    } catch (_) {
      throw RoutineServiceException('No se pudo actualizar la rutina');
    }

    if (response.statusCode != 200) {
      throw RoutineServiceException(
        'Error al actualizar la rutina (${response.statusCode})',
      );
    }

    // update routine-days
    final List<String> reorderDays = [];
    for (var routineDay in payload["days"]) {
      if (routineDay['id'] != null) {
        reorderDays.add(routineDay['id']);
      }
    }

    await _routineDayService.reorderRoutineDay(
      routineId: payload["id"],
      daysId: reorderDays,
    );

    // create & update days
    for (int i = 0; i < payload["days"].length; i++) {
      if (payload["days"][i]["id"] == null) {
        await _routineDayService.createRoutineDay(
          routineId: payload["id"],
          name: payload["days"][i]["name"],
          dayOrder: i + 1,
          routineDay: payload["days"][i],
        );
      } else {
        payload["days"][i]["day_order"] = i + 1;
        await _routineDayService.updateRoutineDay(
          routineDayId: payload["days"][i]["id"],
          routineDay: payload["days"][i],
        );
      }
    }
  }

  Future<void> deleteRoutine(String routineId) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine/$routineId');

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
      throw RoutineServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw RoutineServiceException(
        'Error al eliminar la rutina (${response.statusCode})',
      );
    }
  }

  Future<Routine> duplicateRoutine(String routineId) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/routine/duplicate/$routineId');

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );
    } catch (_) {
      throw RoutineServiceException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Routine.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw RoutineServiceException(
        'Error al duplicar la rutina (${response.statusCode})',
      );
    }
  }

  Future<void> removeDay(String routineDayId) async {
    await _routineDayService.remove(routineDayId);
  }
}
