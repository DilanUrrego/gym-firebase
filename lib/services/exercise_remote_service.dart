import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/exercise_model.dart';

class ExerciseRemoteService {
  // Aquí aplicamos tu requerimiento de la colección DilanU
  final CollectionReference<Map<String, dynamic>> _gymRef =
      FirebaseFirestore.instance.collection('DilanU');

  Future<void> upsertExercise(ExerciseModel exercise) async {
    if (exercise.id == null) return;
    // CREATE / UPDATE: Usamos el ID local como nombre de documento
    await _gymRef.doc(exercise.id.toString()).set(exercise.toFirestore());
  }

  Future<List<ExerciseModel>> fetchExercises() async {
    final snapshot = await _gymRef.get();
    return snapshot.docs.map((doc) {
      return ExerciseModel.fromFirestore(
        doc.data(),
        id: doc.id,
      );
    }).toList();
  }
}