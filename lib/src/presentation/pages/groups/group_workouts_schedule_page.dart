import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/group.dart';
import '../../providers/firestore_providers.dart';

class GroupWorkoutsSchedulePage extends ConsumerStatefulWidget {
  final Group group;
  const GroupWorkoutsSchedulePage({super.key, required this.group});

  @override
  ConsumerState<GroupWorkoutsSchedulePage> createState() =>
      _GroupWorkoutsSchedulePageState();
}

class _GroupWorkoutsSchedulePageState
    extends ConsumerState<GroupWorkoutsSchedulePage> {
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
    final workoutsStream =
        ref.watch(firestoreServiceProvider).getWorkoutsByGroup(widget.group.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.group.name} - Entrenamientos'),
        actions: [
          IconButton(
            icon: Icon(_viewMode == 'calendar' ? Icons.view_list : Icons.calendar_today),
            onPressed: () => setState(
              () => _viewMode = _viewMode == 'calendar' ? 'list' : 'calendar',
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo entrenamiento'),
        onPressed: () {
          _showAddWorkoutDialog(context);
        },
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
    // Agrupar entrenamientos por fecha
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
    TextEditingController exercisesController = TextEditingController();
    TextEditingController notesController = TextEditingController();
    DateTime? selectedDate;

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Nuevo entrenamiento',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration:
                        const InputDecoration(labelText: 'Ejercicios (separados por coma)'),
                    controller: exercisesController,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Notas'),
                    controller: notesController,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(selectedDate == null
                          ? 'Fecha: no seleccionada'
                          : 'Fecha: ${selectedDate!.toLocal().toString().split(' ')[0]}'),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => selectedDate = picked);
                        },
                        child: const Text('Seleccionar fecha'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (selectedDate == null || exercisesController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Completa los campos requeridos')),
                        );
                        return;
                      }
                      await ref.read(firestoreServiceProvider).createWorkout(
                            groupId: widget.group.id,
                            date: selectedDate!,
                            exercises: exercisesController.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList(),
                            notes: notesController.text.trim(),
                          );
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Guardar'),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
