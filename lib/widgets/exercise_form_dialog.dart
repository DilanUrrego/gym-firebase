import 'package:flutter/material.dart';

class ExerciseFormResult {
  final String name;
  final double weight;
  final int reps;

  const ExerciseFormResult({
    required this.name,
    required this.weight,
    required this.reps,
  });
}

class ExerciseFormDialog extends StatefulWidget {
  final String? initialName;
  final double? initialWeight;
  final int? initialReps;

  const ExerciseFormDialog({
    super.key,
    this.initialName,
    this.initialWeight,
    this.initialReps,
  });

  @override
  State<ExerciseFormDialog> createState() => _ExerciseFormDialogState();
}

class _ExerciseFormDialogState extends State<ExerciseFormDialog> {
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Pre-cargar datos si estamos editando
    if (widget.initialName != null) _nameController.text = widget.initialName!;
    if (widget.initialWeight != null) _weightController.text = widget.initialWeight.toString();
    if (widget.initialReps != null) _repsController.text = widget.initialReps.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      ExerciseFormResult(
        name: _nameController.text.trim(),
        weight: double.tryParse(_weightController.text.trim()) ?? 0.0,
        reps: int.tryParse(_repsController.text.trim()) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? 'Nuevo Ejercicio' : 'Editar Ejercicio'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del Ejercicio',
                  hintText: 'Ej. Press de Banca',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingrese un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(
                  labelText: 'Peso (kg)',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || double.tryParse(value) == null) {
                    return 'Ingrese un peso válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _repsController,
                decoration: const InputDecoration(
                  labelText: 'Repeticiones',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || int.tryParse(value) == null) {
                    return 'Ingrese un número de reps';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}