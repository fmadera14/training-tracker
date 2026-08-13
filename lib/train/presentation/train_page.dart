import 'package:flutter/material.dart';
import 'package:training_tracker/components/app_bar_component.dart';
import '../components/quick_workout_card.dart';
import '../components/routine_card.dart';

class TrainPage extends StatelessWidget {
  const TrainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarComponent(
        title: "Train",
        subTitle: "Pick a day or jump into quick workout.",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuickWorkoutCard(),
            SizedBox(height: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                "YOUR ROUTINES",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                  letterSpacing: 0.8,
                ),
              ),
            ),
            SizedBox(height: 8),
            RoutineCard(
              routineName: "Week 1",
              description: "Descripcion de prueba",
            ),
            RoutineCard(routineName: "Week 2"),
            RoutineCard(routineName: "Week 3"),
            RoutineCard(routineName: "Week 4"),
            RoutineCard(routineName: "Week 5"),
            RoutineCard(routineName: "Week 6"),
            RoutineCard(routineName: "Week 7"),
            RoutineCard(routineName: "Week 8"),
          ],
        ),
      ),
    );
  }
}
