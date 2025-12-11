class Workout {
  final String id;
  final String groupId;
  final DateTime date;
  final List<String> exercises;
  final String notes;

  Workout({
    required this.id,
    required this.groupId,
    required this.date,
    required this.exercises,
    required this.notes,
  });
}
