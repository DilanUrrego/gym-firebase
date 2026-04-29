import 'package:flutter/foundation.dart';
import '../data/app_database.dart';
import '../models/exercise_model.dart';
import 'exercise_remote_service.dart';

class ExerciseRepository {
  final AppDatabase localDb;
  final ExerciseRemoteService remoteService;

  ExerciseRepository({
    required this.localDb, 
    required this.remoteService
  });

  // Escucha cambios locales en tiempo real para la UI
  Stream<List<ExerciseModel>> watchExercises() => localDb.watchExercises();

  // Método que faltaba: Descarga datos desde Firebase (DilanU) hacia SQLite local
  Future<void> refreshFromRemote() async {
    try {
      final remoteExercises = await remoteService.fetchExercises();

      for (final exercise in remoteExercises) {
        // Actualiza o inserta en SQLite local
        await localDb.upsertFromRemote(exercise);
      }
      debugPrint('Sincronización desde Firebase (DilanU) completada.');
    } catch (e) {
      debugPrint('Error al refrescar datos desde Firebase: $e');
    }
  }

// CREATE: Guarda local y sube a la nube
  Future<void> addExercise({
    required String name, 
    required double weight, 
    required int reps
  }) async {
    final exercise = ExerciseModel(
      name: name,
      weight: weight,
      reps: reps,
      updatedAt: DateTime.now(),
    );

    // 1. Guardar en SQLite (Drift)
    await localDb.insertExercise(exercise);
    
    
    print('Intentando subir a Firebase... ID: ${exercise.id}');

    // 2. Sincronizar con Firebase (DilanU)
    try {
      await remoteService.upsertExercise(exercise);
      print('¡Subida exitosa a la colección DilanU!');
    } catch (e) {
      debugPrint('Error sincronizando nuevo ejercicio a Firebase: $e');
      print('ERROR FATAL EN FIREBASE: $e');
    }
  }

  // UPDATE: Actualiza peso/reps local y en la nube
  Future<void> updateWeight(ExerciseModel exercise, double newWeight) async {
    if (exercise.id == null) return;

    final updated = exercise.copyWith(
      weight: newWeight, 
      updatedAt: DateTime.now()
    );

    // 1. Update Local
    await localDb.updateExercise(updated);

    // 2. Update Firebase
    try {
      await remoteService.upsertExercise(updated);
    } catch (e) {
      debugPrint('Error al actualizar ejercicio en Firebase: $e');
    }
  }

  // Opcional: Sincronizar cambios locales que no se subieron por falta de internet
  Future<void> syncPendingExercises() async {
    try {
      final localExercises = await localDb.getAllExercises();
      for (final ex in localExercises) {
        await remoteService.upsertExercise(ex);
      }
    } catch (e) {
      debugPrint('Error en sincronización manual: $e');
    }
  }
}