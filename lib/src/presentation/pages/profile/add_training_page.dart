import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';

class AddTrainingPage extends ConsumerStatefulWidget {
  const AddTrainingPage({super.key});

  @override
  ConsumerState<AddTrainingPage> createState() => _AddTrainingPageState();
}

class _AddTrainingPageState extends ConsumerState<AddTrainingPage> {
  final _typeController = TextEditingController();
  final _durationController = TextEditingController();
  final _distanceController = TextEditingController();
  final _intensityController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = false;

  Future<void> _saveTraining() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    setState(() => _isLoading = true);
    await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('trainings').add({
      'type': _typeController.text.trim(),
      'duration': _durationController.text.trim(),
      'distance': _distanceController.text.trim(),
      'intensity': _intensityController.text.trim(),
      'notes': _notesController.text.trim(),
      'date': _selectedDate ?? DateTime.now(),
    });
    setState(() => _isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Añadir entrenamiento')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _typeController,
                    decoration: const InputDecoration(labelText: 'Tipo (carrera, gimnasio, etc.)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _durationController,
                    decoration: const InputDecoration(labelText: 'Duración (minutos)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _distanceController,
                    decoration: const InputDecoration(labelText: 'Distancia (km, opcional)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _intensityController,
                    decoration: const InputDecoration(labelText: 'Intensidad percibida (1-10)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(labelText: 'Notas'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(_selectedDate == null ? 'Fecha: no seleccionada' : 'Fecha: ${_selectedDate!.toLocal().toString().split(' ')[0]}'),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _selectedDate = picked);
                        },
                        child: const Text('Seleccionar fecha'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveTraining,
                    child: const Text('Guardar entrenamiento'),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _typeController.dispose();
    _durationController.dispose();
    _distanceController.dispose();
    _intensityController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
