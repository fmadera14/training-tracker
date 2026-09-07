import 'exercise.dart';

class RoutineExercise {
  RoutineExercise({
    this.id,
    this.routineDayId,
    required this.exercise,
    required this.targetSets,
    required this.targetReps,
    required this.targetWeight,
    required this.exerciseOrder,
    this.notes,
  });

  final String? id; // null si todavía no se guardó en el backend
  final String? routineDayId;
  Exercise exercise;
  int targetSets;
  int targetReps;
  double targetWeight;
  int exerciseOrder;
  String? notes;

  factory RoutineExercise.fromJson(Map<String, dynamic> json) {
    return RoutineExercise(
      id: json['id'] as String,
      routineDayId: json['routine_day_id'] as String,
      exercise: Exercise.fromJson(json['exercise'] as Map<String, dynamic>),
      targetSets: json['target_sets'] as int,
      targetReps: json['target_reps'] as int,
      targetWeight: double.parse(json['target_weight'] as String),
      exerciseOrder: json['exercise_order'] as int,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'exercise_id': exercise.id,
    'target_sets': targetSets,
    'target_reps': targetReps,
    'target_weight': targetWeight,
    'exercise_order': exerciseOrder,
    'notes': notes ?? "",
  };
}
