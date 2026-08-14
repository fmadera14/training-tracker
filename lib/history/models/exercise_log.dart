import './set_log.dart';

class ExerciseLog {
  const ExerciseLog({
    required this.name,
    required this.sets,
  });

  final String name;
  final List<SetLog> sets;
}