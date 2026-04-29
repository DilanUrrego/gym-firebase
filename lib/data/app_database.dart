import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/exercise_model.dart';

part 'app_database.g.dart';

// Definición de la tabla orientada a Gym Log
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get weight => real()();
  IntColumn get reps => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Exercises])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'gym_app_db',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.dart.js'),
      ),
    );
  }

  // Mapeo corregido: usamos remoteId como el ID principal del modelo
  ExerciseModel _mapExerciseToModel(Exercise row) {
    return ExerciseModel(
      id: row.id,
      name: row.name,
      weight: row.weight,
      reps: row.reps,
      updatedAt: row.updatedAt,
    );
  }

  Stream<List<ExerciseModel>> watchExercises() {
    final query = select(exercises)
      ..orderBy([
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);

    return query.watch().map(
      (rows) => rows.map(_mapExerciseToModel).toList(),
    );
  }

  Future<List<ExerciseModel>> getAllExercises() async {
    final rows = await select(exercises).get();
    return rows.map(_mapExerciseToModel).toList();
  }

  // CREATE: Inserta localmente
  Future<int> insertExercise(ExerciseModel exercise) async {
    return await into(exercises).insert(
      ExercisesCompanion.insert(
        id: exercise.id,
        name: exercise.name,
        weight: exercise.weight,
        reps: exercise.reps,
        updatedAt: exercise.updatedAt,
      ),
    );
  }

  // UPDATE: Busca por el nombre o remoteId para actualizar
  Future<void> updateExercise(ExerciseModel exercise) async {
    await (update(exercises)..where((t) => t.id.equals(exercise.id!))).write(
      ExercisesCompanion(
        weight: Value(exercise.weight),
        reps: Value(exercise.reps),
        updatedAt: Value(exercise.updatedAt),
      ),
    );
  }

  // UPSERT desde remoto: La clave para quitar el FormatException
  Future<void> upsertFromRemote(ExerciseModel exercise) async {
    final query = select(exercises)..where((t) => t.id.equals(exercise.id!));
    final existing = await query.getSingleOrNull();

    if (existing == null) {
      // Si no existe, lo insertamos
      await into(exercises).insert(
        ExercisesCompanion.insert(
          id: exercise.id,
          name: exercise.name,
          weight: exercise.weight,
          reps: exercise.reps,
          updatedAt: exercise.updatedAt,
        ),
      );
    } else {
      // Si existe, actualizamos sus valores
      await (update(exercises)..where((t) => t.id.equals(exercise.id!))).write(
        ExercisesCompanion(
          name: Value(exercise.name),
          weight: Value(exercise.weight),
          reps: Value(exercise.reps),
          updatedAt: Value(exercise.updatedAt),
        ),
      );
    }
  }
}