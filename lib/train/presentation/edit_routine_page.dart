import 'package:flutter/material.dart';
import '../data/routine_day_service.dart';
import '../data/routine_exercise_service.dart';
import '../data/routine_service.dart';
import '../domain/routine.dart';
import '../domain/routine_day.dart';
import '../components/day_section.dart';

class EditRoutinePage extends StatefulWidget {
  const EditRoutinePage({super.key, required this.routine});

  final Routine routine;

  @override
  State<EditRoutinePage> createState() => _EditRoutinePageState();
}

class _EditRoutinePageState extends State<EditRoutinePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final List<RoutineDay> _days;

  final _routineService = RoutineService();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.routine.name);
    _descriptionController = TextEditingController(
      text: widget.routine.description ?? '',
    );

    _days = List<RoutineDay>.from(widget.routine.days)
      ..sort((a, b) => a.dayOrder.compareTo(b.dayOrder));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addDay() {
    setState(() {
      _days.add(
        RoutineDay(
          name: "Day ${_days.length + 1}",
          dayOrder: _days.length,
          routineId: widget.routine.id,
        ),
      );
    });
  }

  void _removeDay(int index, String? id) async {
    setState(() {
      _saving = true;
    });

    if (id != null) {
      await _routineService.removeDay(id);
    }

    setState(() {
      _days.removeAt(index);
      _reassignDayOrder();
      _saving = false;
    });
    if (mounted) Navigator.of(context).pop(true);
  }

  void _moveDayUp(int index) {
    if (index == 0) return; // ya está primero
    setState(() {
      final item = _days.removeAt(index);
      _days.insert(index - 1, item);
      _reassignDayOrder();
    });
  }

  void _moveDayDown(int index) {
    if (index == _days.length - 1) return; // ya está último
    setState(() {
      final item = _days.removeAt(index);
      _days.insert(index + 1, item);
      _reassignDayOrder();
    });
  }

  void _reassignDayOrder() {
    for (var i = 0; i < _days.length; i++) {
      _days[i].dayOrder = i;
    }
  }

  Map<String, dynamic> _buildPayload() {
    return {
      'id': widget.routine.id,
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      'days': _days.map((day) => day.toJson()).toList(),
    };
  }

  void _saveRoutine() async {
    setState(() => _saving = true);

    try {
      final payload = _buildPayload();
      print(payload);
      await _routineService.updateRoutine(payload);
      //widget.routine.name = payload["name"];
      if (mounted) Navigator.of(context).pop(true);
    } on RoutineServiceException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } on RoutineDayServiceException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } on RoutineExerciseServiceException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Routine"),
        actions: [
          if (_saving)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Saving...",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            )
          else
            TextButton(onPressed: _saveRoutine, child: const Text("Save")),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Opacity(
          opacity: _saving ? 0.5 : 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FieldLabel("Routine name"),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: "e.g. Push Day",
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _FieldLabel("Description"),
                TextField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: "What's this routine about?",
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "DAYS",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addDay,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text("Add day"),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                if (_days.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        "No days yet. Tap \"Add day\" to get started.",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < _days.length; i++)
                    DaySection(
                      key: ValueKey(_days[i]),
                      day: _days[i],
                      onChanged: () {

                      },
                      onRemove: () => _removeDay(i, _days[i].id),
                      onMoveUp: i == 0 ? null : () => _moveDayUp(i),
                      onMoveDown: i == _days.length - 1
                          ? null
                          : () => _moveDayDown(i),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4, left: 2),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}
