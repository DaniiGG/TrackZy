import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../domain/entities/achievement.dart';
import '../../providers/firestore_providers.dart';

class AssignAchievementPage extends StatefulWidget {
  final String groupId;
  const AssignAchievementPage({super.key, required this.groupId});

  @override
  State<AssignAchievementPage> createState() => _AssignAchievementPageState();
}

class _AssignAchievementPageState extends State<AssignAchievementPage> {
  String? selectedAthleteId;
  String? selectedAchievementId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Asignar logro')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Selecciona atleta'),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('groups').doc(widget.groupId).collection('athletes').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final docs = snapshot.data!.docs;
                return DropdownButton<String>(
                  value: selectedAthleteId,
                  hint: const Text('Atleta'),
                  items: docs.map((d) => DropdownMenuItem(
                    value: d.id,
                    child: Text(d['name'] ?? d.id),
                  )).toList(),
                  onChanged: (v) => setState(() => selectedAthleteId = v),
                );
              },
            ),
            const SizedBox(height: 16),
            const Text('Selecciona logro'),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('achievements').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final docs = snapshot.data!.docs;
                return DropdownButton<String>(
                  value: selectedAchievementId,
                  hint: const Text('Logro'),
                  items: docs.map((d) => DropdownMenuItem(
                    value: d.id,
                    child: Text(d['title'] ?? d.id),
                  )).toList(),
                  onChanged: (v) => setState(() => selectedAchievementId = v),
                );
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: selectedAthleteId != null && selectedAchievementId != null
                  ? () async {
                      final achievementDoc = await FirebaseFirestore.instance.collection('achievements').doc(selectedAchievementId).get();
                      final achievementData = achievementDoc.data();
                      if (achievementData != null) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(selectedAthleteId)
                            .collection('achievements')
                            .doc(selectedAchievementId)
                            .set(achievementData);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logro asignado')));
                      }
                    }
                  : null,
              child: const Text('Asignar logro'),
            ),
          ],
        ),
      ),
    );
  }
}
