import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firestore_service.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/workout.dart';

// Firestore Service
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// Grupos del entrenador
final coachGroupsProvider = StreamProvider.family<List<Group>, String>((ref, coachId) {
  return ref.watch(firestoreServiceProvider).getGroupsByCoach(coachId);
});

// Workouts de un grupo
final groupWorkoutsProvider = StreamProvider.family<List<Workout>, String>((ref, groupId) {
  return ref.watch(firestoreServiceProvider).getWorkoutsByGroup(groupId);
});
