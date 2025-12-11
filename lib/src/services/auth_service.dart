import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/entities/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ Registro de usuario
  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Guardar datos en Firestore
    await _firestore.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'role': role,
      'email': email,
    });
  }

  // ✅ Login (sin devolver AppUser)
  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // ✅ Stream para detectar el usuario actual
  Stream<AppUser?> get userChanges {
  return _auth.authStateChanges().asyncMap((user) async {
    print("📢 authStateChanges emitió: $user");

    if (user == null) {
      print("⛔ No hay usuario autenticado");
      return null;
    }

    print("📄 Buscando documento Firestore del user: ${user.uid}");

    final doc = await _firestore.collection('users').doc(user.uid).get();

    if (!doc.exists) {
      print("❌ Firestore: Documento NO existe");
      return null;
    }

    print("✅ Firestore: Documento encontrado");
    final data = doc.data()!;
    print("📦 Datos Firestore: $data");

    return AppUser(
      uid: user.uid,
      email: data['email'],
      name: data['name'],
      role: data['role'],
    );
  });
}

  // ✅ Cerrar sesión
  Future<void> logout() async {
    await _auth.signOut();
  }
}
