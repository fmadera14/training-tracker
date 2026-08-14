import 'package:flutter/material.dart';
import 'package:training_tracker/components/app_bar_component.dart';
import '../components/history_card.dart';
import '../models/exercise_log.dart';
import '../models/set_log.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Datos de ejemplo
    const exercises = [
      ExerciseLog(
        name: "Bench Press",
        sets: [
          SetLog(reps: 10, weight: 60),
          SetLog(reps: 8, weight: 65),
          SetLog(reps: 8, weight: 65),
        ],
      ),
      ExerciseLog(
        name: "Incline Dumbbell Press",
        sets: [
          SetLog(reps: 12, weight: 20),
          SetLog(reps: 10, weight: 22),
        ],
      ),
      ExerciseLog(
        name: "Tricep Pushdown",
        sets: [
          SetLog(reps: 15, weight: 25),
          SetLog(reps: 12, weight: 27),
          SetLog(reps: 12, weight: 27),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBarComponent(title: "History"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HistoryCard(
              title: "Week 1 - Push Day",
              date: "Aug 12",
              time: "6:30 PM",
              durationMinutes: 72,
              exerciseCount: 4,
              setCount: 11,
              exercises: exercises,
            ),
            HistoryCard(
              title: "Week 1 - Push Day",
              date: "Aug 12",
              time: "6:30 PM",
              durationMinutes: 72,
              exerciseCount: 4,
              setCount: 11,
              exercises: exercises,
            ),
            HistoryCard(
              title: "Week 1 - Push Day",
              date: "Aug 12",
              time: "6:30 PM",
              durationMinutes: 72,
              exerciseCount: 4,
              setCount: 11,
              exercises: exercises,
            ),
          ],
        ),
      ),
    );
  }
}
