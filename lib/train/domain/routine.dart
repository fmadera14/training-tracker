// lib/train/domain/routine.dart
import 'routine_day.dart';

class Routine {
  const Routine({
    required this.id,
    required this.name,
    this.description,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.days,
  });

  final String id;
  final String name;
  final String? description;
  final String? userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<RoutineDay> days;

  factory Routine.fromJson(Map<String, dynamic> json) {
    return Routine(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      userId: json['user_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      days: (json['days'] as List<dynamic>)
          .map((d) => RoutineDay.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}