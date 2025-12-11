import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import 'add_training_page.dart';

class TrainingManagementPage extends ConsumerStatefulWidget {
  const TrainingManagementPage({super.key});

  @override
  ConsumerState<TrainingManagementPage> createState() =>
      _TrainingManagementPageState();
}

class _TrainingManagementPageState extends ConsumerState<TrainingManagementPage> {
  String _filterType = 'Todos';
  DateTime? _filterDateFrom;
  DateTime? _filterDateTo;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis entrenamientos')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo entrenamiento'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTrainingPage()),
          );
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filtros', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        value: _filterType,
                        isExpanded: true,
                        items: ['Todos', 'Carrera', 'Gimnasio', 'Ciclismo', 'Natación', 'Otro']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => _filterType = v ?? 'Todos'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.clear),
                      label: const Text('Limpiar filtros'),
                      onPressed: () {
                        setState(() {
                          _filterType = 'Todos';
                          _filterDateFrom = null;
                          _filterDateTo = null;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: Text(_filterDateFrom == null ? 'Desde' : _filterDateFrom!.toString().split(' ')[0]),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _filterDateFrom ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _filterDateFrom = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: Text(_filterDateTo == null ? 'Hasta' : _filterDateTo!.toString().split(' ')[0]),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _filterDateTo ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _filterDateTo = picked);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('trainings')
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var docs = snapshot.data!.docs;

                // Aplicar filtros
                if (_filterType != 'Todos') {
                  docs = docs.where((d) {
                    final t = d.data() as Map<String, dynamic>;
                    return (t['type'] ?? '').toString().toLowerCase().contains(_filterType.toLowerCase());
                  }).toList();
                }
                if (_filterDateFrom != null) {
                  docs = docs.where((d) {
                    final t = d.data() as Map<String, dynamic>;
                    final date = t['date'] as Timestamp;
                    return date.toDate().isAfter(_filterDateFrom!);
                  }).toList();
                }
                if (_filterDateTo != null) {
                  docs = docs.where((d) {
                    final t = d.data() as Map<String, dynamic>;
                    final date = t['date'] as Timestamp;
                    return date.toDate().isBefore(_filterDateTo!.add(const Duration(days: 1)));
                  }).toList();
                }

                if (docs.isEmpty) {
                  return const Center(child: Text('No hay entrenamientos con estos filtros'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final t = docs[i].data() as Map<String, dynamic>;
                    final date = (t['date'] as Timestamp).toDate();
                    return TrainingCard(
                      trainingId: docs[i].id,
                      userId: user.uid,
                      type: t['type'] ?? 'Entrenamiento',
                      duration: t['duration'] ?? '-',
                      distance: t['distance'] ?? '-',
                      intensity: t['intensity'] ?? '-',
                      notes: t['notes'] ?? '',
                      date: date,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TrainingCard extends StatelessWidget {
  final String trainingId;
  final String userId;
  final String type;
  final dynamic duration;
  final dynamic distance;
  final dynamic intensity;
  final String notes;
  final DateTime date;

  const TrainingCard({
    super.key,
    required this.trainingId,
    required this.userId,
    required this.type,
    required this.duration,
    required this.distance,
    required this.intensity,
    required this.notes,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: _getTypeIcon(),
        title: Text(type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(date.toLocal().toString().split(' ')[0]),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Text('Editar'),
              onTap: () {
                // Navegar a pantalla de edición
              },
            ),
            PopupMenuItem(
              child: const Text('Eliminar'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Eliminar entrenamiento'),
                    content: const Text('¿Estás seguro?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(userId)
                              .collection('trainings')
                              .doc(trainingId)
                              .delete();
                          Navigator.pop(context);
                        },
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatRow('⏱️ Duración', '$duration min'),
                const SizedBox(height: 8),
                _buildStatRow('📏 Distancia', '$distance km'),
                const SizedBox(height: 8),
                _buildStatRow('💪 Intensidad', '$intensity/10'),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Notas:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(notes, style: const TextStyle(fontSize: 13)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Icon _getTypeIcon() {
    switch (type.toLowerCase()) {
      case 'carrera':
        return const Icon(Icons.directions_run, color: Colors.blue);
      case 'gimnasio':
        return const Icon(Icons.fitness_center, color: Colors.red);
      case 'ciclismo':
        return const Icon(Icons.two_wheeler, color: Colors.green);
      case 'natación':
        return const Icon(Icons.pool, color: Colors.cyan);
      default:
        return const Icon(Icons.sports, color: Colors.orange);
    }
  }
}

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
    if (_typeController.text.isEmpty || _durationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa los campos requeridos')),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('trainings').add({
        'type': _typeController.text.trim(),
        'duration': int.tryParse(_durationController.text) ?? 0,
        'distance': double.tryParse(_distanceController.text) ?? 0.0,
        'intensity': int.tryParse(_intensityController.text) ?? 0,
        'notes': _notesController.text.trim(),
        'date': _selectedDate ?? DateTime.now(),
      });
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo entrenamiento')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Tipo de entrenamiento',
                              prefixIcon: Icon(Icons.sports),
                            ),
                            value: _typeController.text.isEmpty ? null : _typeController.text,
                            items: ['Carrera', 'Gimnasio', 'Ciclismo', 'Natación', 'Otro']
                                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) _typeController.text = v;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _durationController,
                            decoration: const InputDecoration(
                              labelText: 'Duración (minutos)',
                              prefixIcon: Icon(Icons.timer),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _distanceController,
                            decoration: const InputDecoration(
                              labelText: 'Distancia (km)',
                              prefixIcon: Icon(Icons.map),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _intensityController,
                            decoration: const InputDecoration(
                              labelText: 'Intensidad (1-10)',
                              prefixIcon: Icon(Icons.whatshot),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _notesController,
                            decoration: const InputDecoration(
                              labelText: 'Notas (opcional)',
                              prefixIcon: Icon(Icons.notes),
                            ),
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedDate == null
                                    ? 'Selecciona fecha'
                                    : _selectedDate!.toLocal().toString().split(' ')[0],
                                style: const TextStyle(fontSize: 16),
                              ),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.calendar_today),
                                label: const Text('Seleccionar'),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) setState(() => _selectedDate = picked);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar entrenamiento'),
                      onPressed: _saveTraining,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _durationController.dispose();
    _distanceController.dispose();
    _intensityController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
