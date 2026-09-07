// lib/train/domain/exercise.dart
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.userId,
  });

  final String id;
  final String name;
  final String muscleGroup;
  final String? userId;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: json['mouscle_group'] as String, // typo tal la API
      userId: json['user_id'] as String?,
    );
  }
}
