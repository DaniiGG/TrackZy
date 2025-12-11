import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/group.dart';
import '../../providers/firestore_providers.dart';
import 'assign_achievement_page.dart';

class GroupDetailPage extends ConsumerStatefulWidget {
  final Group group;
  const GroupDetailPage({super.key, required this.group});

  @override
  ConsumerState<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends ConsumerState<GroupDetailPage> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  String _viewMode = 'calendar'; // calendar o lista

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final workoutsStream = ref.watch(firestoreServiceProvider)
        .getWorkoutsByGroup(widget.group.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.group.name} - Entrenamientos'),
        actions: [
          IconButton(
            icon: Icon(_viewMode == 'calendar'
                ? Icons.view_list
                : Icons.calendar_today),
            onPressed: () => setState(
              () => _viewMode =
                  _viewMode == 'calendar' ? 'list' : 'calendar',
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Nuevo entrenamiento'),
            onPressed: () {
              _showAddWorkoutDialog(context);
            },
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            icon: const Icon(Icons.emoji_events),
            label: const Text('Asignar logro'),
            heroTag: 'assign_achievement',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AssignAchievementPage(groupId: widget.group.id),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<dynamic>>(
        stream: workoutsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final workouts = snapshot.data ?? [];
          workouts.sort((a, b) => a.date.compareTo(b.date));

          if (_viewMode == 'calendar') {
            return _buildCalendarView(workouts);
          } else {
            return _buildListView(workouts);
          }
        },
      ),
    );
  }

  Widget _buildCalendarView(List<dynamic> workouts) {
    final workoutsByDate = <String, List<dynamic>>{};
    for (final w in workouts) {
      final dateStr = w.date.toLocal().toString().split(' ')[0];
      workoutsByDate.putIfAbsent(dateStr, () => []).add(w);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(
                      _focusedDay.year,
                      _focusedDay.month - 1,
                    );
                  });
                },
              ),
              Text(
                '${_focusedDay.month}/${_focusedDay.year}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(
                      _focusedDay.year,
                      _focusedDay.month + 1,
                    );
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: _getDaysInMonth(_focusedDay),
            itemBuilder: (context, index) {
              final day = index + 1;
              final date = DateTime(
                _focusedDay.year,
                _focusedDay.month,
                day,
              );
              final dateStr = date.toString().split(' ')[0];
              final dayWorkouts = workoutsByDate[dateStr] ?? [];
              final isToday = DateTime.now().toString().split(' ')[0] == dateStr;

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = date),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isToday
                        ? Colors.blue.withOpacity(0.3)
                        : _selectedDay == date
                            ? Colors.grey.withOpacity(0.3)
                            : Colors.transparent,
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.5),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day.toString(),
                        style: TextStyle(
                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (dayWorkouts.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${dayWorkouts.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(),
        Expanded(
          child: _buildDayWorkoutsList(workoutsByDate),
        ),
      ],
    );
  }

  Widget _buildDayWorkoutsList(Map<String, List<dynamic>> workoutsByDate) {
    final selectedDateStr = _selectedDay.toString().split(' ')[0];
    final dayWorkouts = workoutsByDate[selectedDateStr] ?? [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Entrenamientos del $selectedDateStr',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Expanded(
          child: dayWorkouts.isEmpty
              ? const Center(child: Text('Sin entrenamientos este día'))
              : ListView.separated(
                  itemCount: dayWorkouts.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, i) {
                    final w = dayWorkouts[i];
                    return ListTile(
                      leading: const Icon(Icons.fitness_center),
                      title: Text('Entrenamiento ${i + 1}'),
                      subtitle: Text(
                        'Ejercicios: ${(w.exercises as List).join(", ")}\nNotas: ${w.notes.isEmpty ? "Sin notas" : w.notes}',
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildListView(List<dynamic> workouts) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: workouts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final w = workouts[i];
        final dateStr = w.date.toLocal().toString().split(' ')[0];

        return Card(
          elevation: 2,
          child: ExpansionTile(
            leading: const Icon(Icons.fitness_center),
            title: Text('Entrenamiento ${i + 1}'),
            subtitle: Text(dateStr),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ejercicios:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: (w.exercises as List)
                          .map((e) => Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle, size: 16),
                                    const SizedBox(width: 8),
                                    Text(e),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                    if (w.notes.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Notas:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(w.notes),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int _getDaysInMonth(DateTime date) {
    if (date.month == 12) {
      return DateTime(date.year + 1, 1, 0).day;
    }
    return DateTime(date.year, date.month + 1, 0).day;
  }

  void _showAddWorkoutDialog(BuildContext context) {
    TextEditingController customExerciseController = TextEditingController();
    TextEditingController notesController = TextEditingController();
    DateTime? selectedDate;
    List<String> selectedExercises = [];

    const List<String> predefinedExercises = [
      'Flexiones',
      'Sentadillas',
      'Abdominales',
      'Lagartijas',
      'Burpees',
      'Plancha',
      'Saltos',
      'Carrera',
      'Natación',
      'Ciclismo',
      'Levantamiento de pesas',
      'Estiramiento',
      'Yoga',
      'Pilates',
      'HIIT',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nuevo entrenamiento',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Selecciona ejercicios',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: predefinedExercises
                          .map(
                            (exercise) => FilterChip(
                              label: Text(exercise),
                              selected: selectedExercises.contains(exercise),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    selectedExercises.add(exercise);
                                  } else {
                                    selectedExercises.remove(exercise);
                                  }
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'O agrega un ejercicio personalizado',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customExerciseController,
                            decoration: const InputDecoration(
                              labelText: 'Nuevo ejercicio',
                              hintText: 'Ej: Boxeo, Crossfit, etc.',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (customExerciseController.text.trim().isNotEmpty) {
                              setState(() {
                                selectedExercises
                                    .add(customExerciseController.text.trim());
                                customExerciseController.clear();
                              });
                            }
                          },
                          child: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    if (selectedExercises.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Ejercicios seleccionados',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: selectedExercises
                            .map(
                              (exercise) => Chip(
                                label: Text(exercise),
                                onDeleted: () {
                                  setState(
                                      () => selectedExercises.remove(exercise));
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text(
                      'Notas (opcional)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notas del entrenamiento',
                        hintText: 'Series, repeticiones, intensidad, etc.',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Fecha del entrenamiento',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedDate == null
                                ? 'Selecciona una fecha'
                                : 'Fecha: ${selectedDate!.toLocal().toString().split(' ')[0]}',
                            style: const TextStyle(fontSize: 14),
                          ),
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
                            if (picked != null) {
                              setState(() => selectedDate = picked);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.close),
                            label: const Text('Cancelar'),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.save),
                            label: const Text('Guardar'),
                            onPressed: () async {
                              if (selectedDate == null ||
                                  selectedExercises.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Selecciona fecha y al menos un ejercicio'),
                                  ),
                                );
                                return;
                              }
                              await ref
                                  .read(firestoreServiceProvider)
                                  .createWorkout(
                                    groupId: widget.group.id,
                                    date: selectedDate!,
                                    exercises: selectedExercises,
                                    notes: notesController.text.trim(),
                                  );
                              if (context.mounted) Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
