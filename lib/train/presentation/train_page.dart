import 'package:flutter/material.dart';
import 'package:training_tracker/components/app_bar_component.dart';
import '../components/quick_workout_card.dart';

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

class RoutineCard extends StatelessWidget {
  const RoutineCard({super.key, required this.routineName, this.description});

  final String routineName;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          /* abrir la rutina */
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Ícono principal en un círculo de color
              CircleAvatar(
                radius: 20,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.checklist,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              SizedBox(width: 12),

              // Nombre + subtítulo, ocupa el espacio disponible
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      routineName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (description != null)
                      Text(
                        description!,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                  ],
                ),
              ),

              // Acciones secundarias agrupadas en un menú
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert),
                onSelected: (action) {
                  if (action == 'copy') {
                    /* duplicar rutina */
                  } else if (action == 'delete') {
                    /* borrar rutina */
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'copy',
                    child: Row(
                      children: [
                        Icon(Icons.copy, size: 18),
                        SizedBox(width: 8),
                        Text('Duplicate'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
