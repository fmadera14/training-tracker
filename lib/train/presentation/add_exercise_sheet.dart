// lib/train/presentation/add_exercise_sheet.dart
import 'package:flutter/material.dart';
import '../domain/exercise.dart';
import '../domain/routine_exercise.dart';

class AddExerciseSheet extends StatefulWidget {
  const AddExerciseSheet({
    super.key,
    required this.availableExercises,
    required this.nextOrder,
  });

  final List<Exercise> availableExercises;
  final int nextOrder;

  @override
  State<AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<AddExerciseSheet> {
  Exercise? _selectedExercise;
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '10');
  final _weightController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_selectedExercise == null) return;

    final routineExercise = RoutineExercise(
      exercise: _selectedExercise!,
      targetSets: int.tryParse(_setsController.text) ?? 0,
      targetReps: int.tryParse(_repsController.text) ?? 0,
      targetWeight: double.tryParse(_weightController.text) ?? 0,
      exerciseOrder: widget.nextOrder,
      notes: _notesController.text,
    );

    Navigator.of(context).pop(routineExercise);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.availableExercises
        .where((e) => e.name.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Padding(
      // Sube el sheet cuando aparece el teclado
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Add exercise",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),

                if (_selectedExercise == null) ...[
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: "Search exercise",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                  const SizedBox(height: 8),
                  ...filtered.map(
                    (e) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(e.name),
                      subtitle: Text(e.muscleGroup),
                      onTap: () => setState(() => _selectedExercise = e),
                    ),
                  ),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        "No exercises found",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                ] else ...[
                  // Ejercicio ya elegido: mostrar targets
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedExercise!.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedExercise = null),
                        child: const Text("Change"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _NumberField(
                          label: "Sets",
                          controller: _setsController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NumberField(
                          label: "Reps",
                          controller: _repsController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NumberField(
                          label: "Weight (kg)",
                          controller: _weightController,
                          allowDecimal: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: "Notes (optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _confirm,
                      child: const Text("Add"),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    this.allowDecimal = false,
  });

  final String label;
  final TextEditingController controller;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}