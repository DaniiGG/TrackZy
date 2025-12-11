import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'training_management_page.dart';

// Widget para mostrar el historial de entrenamientos
class TrainingsList extends StatelessWidget {
  final String userId;
  const TrainingsList({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('trainings')
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Text('No hay entrenamientos registrados');
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, i) {
            final t = docs[i].data() as Map<String, dynamic>;
            return ListTile(
              title: Text(t['type'] ?? 'Entrenamiento'),
              subtitle: Text('Duración: ${t['duration'] ?? '-'} min | Distancia: ${t['distance'] ?? '-'} km\nIntensidad: ${t['intensity'] ?? '-'} | Fecha: ${t['date'] != null ? (t['date'] as Timestamp).toDate().toLocal().toString().split(' ')[0] : '-'}'),
              trailing: t['notes'] != null && t['notes'].isNotEmpty ? const Icon(Icons.note) : null,
              onTap: t['notes'] != null && t['notes'].isNotEmpty
                  ? () => showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Notas'),
                          content: Text(t['notes']),
                        ),
                      )
                  : null,
            );
          },
        );
      },
    );
  }
}

@override
class AthleteProfilePage extends ConsumerWidget {
  const AthleteProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: Text('No hay usuario logueado')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil de Atleta')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            TrainingsList(userId: user.uid),
            const SizedBox(height: 32),
            const Text('Logros', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            AchievementsList(userId: user.uid),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TrainingManagementPage()),
        ),
        icon: const Icon(Icons.fitness_center),
        label: const Text('Entrenamientos'),
      ),
    );
  }
}

// Widget para mostrar los logros asignados al atleta
class AchievementsList extends StatelessWidget {
  final String userId;
  const AchievementsList({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('achievements')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Text('Sin logros aún');
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, i) {
            final a = docs[i].data() as Map<String, dynamic>;
            return ListTile(
              leading: a['icon'] != null && a['icon'].isNotEmpty
                  ? CircleAvatar(child: Text(a['icon']))
                  : const CircleAvatar(child: Icon(Icons.emoji_events)),
              title: Text(a['title'] ?? 'Logro'),
              subtitle: Text(a['description'] ?? ''),
            );
          },
        );
      },
    );
  }
}
