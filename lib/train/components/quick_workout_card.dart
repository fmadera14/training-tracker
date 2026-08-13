import 'package:flutter/material.dart';

class QuickWorkoutCard extends StatelessWidget {
  const QuickWorkoutCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    Text(
                      "Quick workout",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Start with no plan - add exercises as you go",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  /* Abrir Workout */
                },
                icon: Icon(Icons.play_arrow_outlined),
                label: const Text("Start"),
              ),
            ],
          ),
        ),
    );
  }
}
