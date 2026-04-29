import 'package:uuid/uuid.dart';

class ExerciseModel {
  final String id;
  final String name;
  final double weight;
  final int reps;
  final DateTime updatedAt;

  ExerciseModel({
    String? id,
    required this.name,
    required this.weight,
    required this.reps,
    required this.updatedAt,
  }): id = id ?? const Uuid().v4();

  ExerciseModel copyWith({
    String? id,
    String? name,
    double? weight,
    int? reps,
    DateTime? updatedAt,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id' : id,
      'name': name,
      'weight': weight,
      'reps': reps,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ExerciseModel.fromFirestore(Map<String, dynamic> map, {required String id}) {
    return ExerciseModel(
      id: map['id'] ?? id,
      name: map['name'] as String? ?? '',
      weight: (map['weight'] as num? ?? 0.0).toDouble(),
      reps: map['reps'] as int? ?? 0,
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}