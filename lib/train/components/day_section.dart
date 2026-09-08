import 'package:flutter/material.dart';
import 'package:training_tracker/train/data/routine_exercise_service.dart';
import '../data/exercise_service.dart';
import '../domain/exercise.dart';
import '../domain/routine_day.dart';
import '../domain/routine_exercise.dart';
import 'add_exercise_sheet.dart';

class DaySection extends StatefulWidget {
  const DaySection({
    super.key,
    required this.day,
    required this.onChanged,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final RoutineDay day;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  State<DaySection> createState() => _DaySectionState();
}

class _DaySectionState extends State<DaySection> {
  late final TextEditingController _nameController;

  final _exerciseService = ExerciseService();
  late Future<List<Exercise>> _exercisesFuture;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.day.name);
    _exercisesFuture = _exerciseService.getExercises();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addExercise(List<Exercise> availableExercises) async {
    final result = await showModalBottomSheet<RoutineExercise>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddExerciseSheet(
        availableExercises: availableExercises,
        nextOrder: widget.day.exercises.length,
      ),
    );

    if (result != null) {
      setState(() {
        widget.day.exercises.add(result);
      });
      widget.onChanged();
    }
  }

  void _retryLoadExercises() {
    setState(() {
      _exercisesFuture = _exerciseService.getExercises();
    });
  }

  void _removeExercise(int index) {
    setState(() {
      widget.day.exercises.removeAt(index);
      widget.day.reassignExerciseOrder();
    });
    widget.onChanged();
  }

  void _moveExerciseUp(int index) {
    if (index == 0) return;
    setState(() {
      final exercises = widget.day.exercises;
      final item = exercises.removeAt(index);
      exercises.insert(index - 1, item);
      widget.day.reassignExerciseOrder();
    });
    widget.onChanged();
  }

  void _moveExerciseDown(int index) {
    if (index == widget.day.exercises.length - 1) return;
    setState(() {
      final exercises = widget.day.exercises;
      final item = exercises.removeAt(index);
      exercises.insert(index + 1, item);
      widget.day.reassignExerciseOrder();
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Botones mover día + nombre editable + botón eliminar ---
            Row(
              children: [
                // Flechas de mover el día arriba/abajo, apiladas
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 24,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        icon: const Icon(Icons.keyboard_arrow_up),
                        onPressed: widget.onMoveUp,
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      height: 24,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        onPressed: widget.onMoveDown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: "Day name",
                    ),
                    onChanged: (value) {
                      widget.day.name = value;
                      widget.onChanged();
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),

            if (widget.day.exercises.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  "No exercises yet",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              )
            else
              for (var i = 0; i < widget.day.exercises.length; i++)
                _ExerciseTile(
                  key: ValueKey(widget.day.exercises[i]),
                  routineExercise: widget.day.exercises[i],
                  onDelete: () => _removeExercise(i),
                  onMoveUp: i == 0 ? null : () => _moveExerciseUp(i),
                  onMoveDown: i == widget.day.exercises.length - 1
                      ? null
                      : () => _moveExerciseDown(i),
                  onChanged: widget.onChanged,
                ),

            const SizedBox(height: 4),

            FutureBuilder<List<Exercise>>(
              future: _exercisesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Loading exercises...",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Couldn't load exercises",
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: _retryLoadExercises,
                        child: const Text("Retry"),
                      ),
                    ],
                  );
                }

                final exercises = snapshot.data ?? [];

                return TextButton.icon(
                  onPressed: exercises.isEmpty
                      ? null
                      : () => _addExercise(exercises),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Add exercise"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// _ExerciseTile y _NumberField quedan exactamente igual, sin cambios

class _ExerciseTile extends StatefulWidget {
  const _ExerciseTile({
    super.key,
    required this.routineExercise,
    required this.onDelete,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onChanged,
  });

  final RoutineExercise routineExercise;
  final VoidCallback onDelete;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onChanged;

  @override
  State<_ExerciseTile> createState() => _ExerciseTileState();
}

class _ExerciseTileState extends State<_ExerciseTile> {
  late final TextEditingController _targetSetsController;
  late final TextEditingController _targetRepsController;
  late final TextEditingController _targetWeightController;

  final _routineExerciseService = RoutineExerciseService();
  bool _deleting = false;

  Future<void> _removeExercise() async {
    if (widget.routineExercise.id != null) {
      await _routineExerciseService.remove(widget.routineExercise.id!);
    }
  }

  Future<void> _handleDelete() async {
    setState(() => _deleting = true);

    try {
      await _removeExercise();
      widget.onDelete();
      // Nota: no hace falta setState(() => _deleting = false) acá si
      // onDelete() saca este widget del árbol (lo normal en este flujo).
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Couldn't delete exercise: $e")));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _targetSetsController = TextEditingController(
      text: widget.routineExercise.targetSets.toString(),
    );
    _targetRepsController = TextEditingController(
      text: widget.routineExercise.targetReps.toString(),
    );
    _targetWeightController = TextEditingController(
      text: widget.routineExercise.targetWeight.toString(),
    );
  }

  @override
  void dispose() {
    _targetSetsController.dispose();
    _targetRepsController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.routineExercise.exercise;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Flechas de mover arriba/abajo, apiladas
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 32,
                height: 28,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  icon: const Icon(Icons.keyboard_arrow_up),
                  onPressed: _deleting ? null : widget.onMoveUp,
                ),
              ),
              SizedBox(
                width: 32,
                height: 28,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  onPressed: _deleting ? null : widget.onMoveDown,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),

          // Nombre + campos editables del ejercicio
          Expanded(
            child: Opacity(
              opacity: _deleting ? 0.5 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    e.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    e.muscleGroup,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _NumberField(
                          label: "Sets",
                          controller: _targetSetsController,
                          onChanged: (value) {
                            widget.routineExercise.targetSets =
                                int.tryParse(value) ??
                                widget.routineExercise.targetSets;
                            widget.onChanged();
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _NumberField(
                          label: "Reps",
                          controller: _targetRepsController,
                          onChanged: (value) {
                            widget.routineExercise.targetReps =
                                int.tryParse(value) ??
                                widget.routineExercise.targetReps;
                            widget.onChanged();
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _NumberField(
                          label: "Weight",
                          controller: _targetWeightController,
                          allowDecimal: true,
                          onChanged: (value) {
                            widget.routineExercise.targetWeight =
                                double.tryParse(value) ??
                                widget.routineExercise.targetWeight;
                            widget.onChanged();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Botón de eliminar, con loader mientras se procesa
          SizedBox(
            width: 32,
            height: 32,
            child: _deleting
                ? const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _handleDelete,
                  ),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.allowDecimal = false,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
