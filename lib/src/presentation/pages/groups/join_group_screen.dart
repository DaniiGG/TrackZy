import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';

class JoinGroupScreen extends ConsumerWidget {
  final String inviteCode;
  const JoinGroupScreen({required this.inviteCode, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Unirse a grupo")),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("¿Quieres unirte al grupo con código: $inviteCode?"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final firestore = FirebaseFirestore.instance;

                // Buscar grupo con el código
                final snapshot = await firestore
                    .collection('groups')
                    .where('inviteCode', isEqualTo: inviteCode)
                    .limit(1)
                    .get();

                if (snapshot.docs.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Código no válido ❌")),
                  );
                  return;
                }

                final groupDoc = snapshot.docs.first.reference;

                await groupDoc.update({
                  'athletes': FieldValue.arrayUnion([user?.uid])
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Te has unido al grupo ✅")),
                );

                Navigator.pop(context);
              },
              child: const Text("Unirme"),
            ),
          ],
        ),
      ),
    );
  }
}
