import 'package:flutter/material.dart';
import 'package:training_tracker/components/app_bar_component.dart';
import '../components/quick_workout_card.dart';
import '../components/routine_card.dart';
import '../data/routine_service.dart';
import '../domain/routine.dart';
import '../components/create_routine_dialog.dart';

class TrainPage extends StatefulWidget {
  const TrainPage({super.key});

  @override
  State<TrainPage> createState() => _TrainPageState();
}

class _TrainPageState extends State<TrainPage> {
  final _routineService = RoutineService();

  late Future<List<Routine>> _routinesFuture;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _routinesFuture = _routineService.getRoutines();
  }

  Future<void> _reload() async {
    setState(() {
      _routinesFuture = _routineService.getRoutines();
    });
    await _routinesFuture;
  }

  Future<void> _openCreateRoutineDialog() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const CreateRoutineDialog(),
    );

    if (result == null) return; // canceló

    setState(() => _creating = true);

    try {
      await _routineService.createRoutine(
        name: result['name']!,
        description:
        result['description']!.isEmpty ? null : result['description'],
      );
      await _reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't create routine: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarComponent(
        title: "Train",
        subTitle: "Pick a day or jump into quick workout.",
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _creating ? null : _openCreateRoutineDialog,
        child: _creating
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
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
                    color: Colors.grey,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              FutureBuilder<List<Routine>>(
                future: _routinesFuture,
                builder: (context, snapshot) {
                  // --- Cargando ---
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  // --- Error ---
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.grey[500], size: 32),
                            const SizedBox(height: 8),
                            Text(
                              "Couldn't load routines",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _reload,
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final routines = snapshot.data ?? [];

                  // --- Vacío ---
                  if (routines.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          "No routines yet",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    );
                  }

                  // --- Datos cargados ---
                  return Column(
                    children: [
                      for (final routine in routines)
                        RoutineCard(
                          routine: routine,
                          onRoutineChanged: _reload,
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}