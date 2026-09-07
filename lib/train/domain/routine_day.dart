// lib/train/domain/routine_day.dart
import 'routine_exercise.dart';

class RoutineDay {
  RoutineDay({
    this.id,
    this.routineId,
    required this.name,
    required this.dayOrder,
    List<RoutineExercise>? exercises,
  }) : exercises = exercises ?? [];

  final String? id; // null si todavía no se guardó en el backend
  final String? routineId;
  String name;
  int dayOrder;
  final List<RoutineExercise> exercises;

  factory RoutineDay.fromJson(Map<String, dynamic> json) {
    return RoutineDay(
      id: json['id'] as String,
      routineId: json['routine_id'] as String,
      name: json['name'] as String,
      dayOrder: json['day_order'] as int,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => RoutineExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  void reassignExerciseOrder() {
    for (var i = 0; i < exercises.length; i++) {
      exercises[i].exerciseOrder = i;
    }
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id, // solo si ya existe en el backend
    'name': name,
    'day_order': dayOrder,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };
}