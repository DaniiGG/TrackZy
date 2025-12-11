import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/entities/group.dart';
import '../domain/entities/workout.dart';
import 'dart:math';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Crear entrenamiento
  Future<void> createWorkout({
    required String groupId,
    required DateTime date,
    required List<String> exercises,
    required String notes,
  }) async {
    final docRef = _firestore.collection('workouts').doc();
    await docRef.set({
      'groupId': groupId,
      'date': Timestamp.fromDate(date),
      'exercises': exercises,
      'notes': notes,
    });
  }

  // Obtener workouts por grupo
  Stream<List<Workout>> getWorkoutsByGroup(String groupId) {
    return _firestore
        .collection('workouts')
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return Workout(
                id: doc.id,
                groupId: data['groupId'],
                date: (data['date'] as Timestamp).toDate(),
                exercises: List<String>.from(data['exercises']),
                notes: data['notes'],
              );
            }).toList());
  }

  // Obtener grupos de un entrenador
  Stream<List<Group>> getGroupsByCoach(String coachId) {
    return _firestore
        .collection('groups')
        .where('coachId', isEqualTo: coachId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return Group(
                id: doc.id,
                name: data['name'],
                coachId: data['coachId'],
                athletes: List<String>.from(data['athletes']),
              );
            }).toList());
  }

  // Obtener grupos de un atleta
Stream<List<Group>> getGroupsByAthlete(String athleteUid) {
  return _firestore
      .collection('groups')
      .where('athletes', arrayContains: athleteUid)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return Group(
              id: doc.id,
              name: data['name'],
              coachId: data['coachId'],
              athletes: List<String>.from(data['athletes'] ?? []),
            );
          }).toList());
}


  String _generateInviteCode() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rnd = Random();
  return String.fromCharCodes(
    Iterable.generate(6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
  );
}

Future<String> createGroupWithInvite({
  required String name,
  required String coachId,
}) async {
  final code = _generateInviteCode();
  final docRef = _firestore.collection('groups').doc();

  await docRef.set({
    'name': name,
    'coachId': coachId,
    'athletes': [],
    'inviteCode': code,
  });

  // Devuelve el link que se puede compartir
  return 'http://localhost:59380/invite/$code';
}


  // 🔹 Crear grupo y devolver link de invitación
  Future<String> createGroup({
    required String name,
    required String coachId,
  }) async {
    final inviteCode = _generateInviteCode();

    final doc = await _firestore.collection('groups').add({
      'name': name,
      'coachId': coachId,
      'athletes': [],
      'inviteCode': inviteCode,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 🔹 Link que luego se comparte
    return 'http://localhost:59380/invite/$inviteCode';
  }

  // 🔹 Añadir atleta a grupo
  Future<void> addAthleteToGroup({
    required String groupId,
    required String athleteUid,
  }) async {
    await _firestore.collection('groups').doc(groupId).update({
      'athletes': FieldValue.arrayUnion([athleteUid]),
    });
  }
}
