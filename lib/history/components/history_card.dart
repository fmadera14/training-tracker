import 'package:flutter/material.dart';
import '../models/exercise_log.dart';

class HistoryCard extends StatefulWidget {
  const HistoryCard({
    super.key,
    required this.title,
    required this.date,
    required this.time,
    required this.durationMinutes,
    required this.exerciseCount,
    required this.setCount,
    required this.exercises,
  });

  final String title;
  final String date;
  final String time;
  final int durationMinutes;
  final int exerciseCount;
  final int setCount;
  final List<ExerciseLog> exercises;

  @override
  State<HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<HistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final subtitleColor = Colors.grey[600];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => _expanded = !_expanded);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header (siempre visible) ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                    Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.fitness_center,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Ícono que rota al expandir/colapsar
                            AnimatedRotation(
                              turns: _expanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(Icons.keyboard_arrow_down,
                                  color: Colors.grey[500]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 13, color: subtitleColor),
                            const SizedBox(width: 4),
                            Text(
                              "${widget.date} · ${widget.time} · ${widget.durationMinutes}min",
                              style:
                              TextStyle(fontSize: 12, color: subtitleColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${widget.exerciseCount} exercises · ${widget.setCount} sets",
                          style: TextStyle(fontSize: 12, color: subtitleColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // --- Contenido expandible ---
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: _ExerciseList(exercises: widget.exercises),
                crossFadeState: _expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
                sizeCurve: Curves.easeInOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseList extends StatelessWidget {
  const _ExerciseList({required this.exercises});

  final List<ExerciseLog> exercises;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 52),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 10),
          for (final exercise in exercises) ...[
            Text(
              exercise.name,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < exercise.sets.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  "Set ${i + 1}: ${exercise.sets[i].reps} reps × ${exercise.sets[i].weight}kg",
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}