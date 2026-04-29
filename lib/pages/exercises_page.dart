import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/exercise_model.dart';
import '../services/exercise_repository.dart';
import '../widgets/exercise_form_dialog.dart';
import '../widgets/exercise_tile.dart';

class ExercisesPage extends StatefulWidget {
  final ExerciseRepository repository;

  const ExercisesPage({
    super.key,
    required this.repository,
  });

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  late final Stream<List<ExerciseModel>> _exercisesStream;

  @override
  void initState() {
    super.initState();
    // Escuchamos los cambios de Drift/SQLite
    _exercisesStream = widget.repository.watchExercises();
    // Cargamos datos iniciales de Firebase (DilanU) al iniciar
    widget.repository.refreshFromRemote();
  }

  // Método para Agregar un nuevo ejercicio
  Future<void> _addExercise() async {
    final result = await showDialog<ExerciseFormResult>(
      context: context,
      builder: (_) => const ExerciseFormDialog(),
    );

    if (result == null) return;

    await widget.repository.addExercise(
      name: result.name,
      weight: result.weight,
      reps: result.reps,
    );
  }

  // Método para Editar/Actualizar peso de un ejercicio existente
  Future<void> _editExercise(ExerciseModel exercise) async {
    final result = await showDialog<ExerciseFormResult>(
      context: context,
      builder: (_) => ExerciseFormDialog(
        initialName: exercise.name,
        initialWeight: exercise.weight,
        initialReps: exercise.reps,
      ),
    );

    if (result == null) return;

    // Actualizamos tanto local como en la nube
    await widget.repository.updateWeight(exercise, result.weight);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym Log - DilanU')
      ),
      body: StreamBuilder<List<ExerciseModel>>(
        stream: _exercisesStream,
        builder: (context, snapshot) {
          final exercises = snapshot.data ?? const [];

          if (snapshot.connectionState == ConnectionState.waiting && exercises.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (exercises.isEmpty) {
            return const Center(
              child: Text('No hay ejercicios registrados en DilanU'),
            );
          }

          return ListView.builder(
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return ExerciseTile(
                exercise: exercise,
                onTap: () => _editExercise(exercise),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExercise,
        tooltip: 'Agregar Ejercicio',
        child: const Icon(Icons.add),
      ),
    );
  }
}