import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/auth_provider.dart';
import '../../providers/firestore_providers.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final firestore = ref.watch(firestoreServiceProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Crear grupo")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nombre del grupo",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: () async {
                      if (_nameController.text.trim().isEmpty) return;

                      setState(() => _loading = true);

                      final link = await firestore.createGroup(
                        name: _nameController.text.trim(),
                        coachId: user?.uid ?? '',
                      );

                      setState(() => _loading = false);

                      // Mostrar diálogo con el link + opción de compartir
                      if (context.mounted) {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text("Grupo creado ✅"),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("Comparte este enlace con tus atletas:"),
                                const SizedBox(height: 8),
                                SelectableText(link),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.share),
                                  label: const Text("Compartir"),
                                  onPressed: () => SharePlus.instance.share(
                                      'Únete a mi grupo de atletismo: $link' as ShareParams),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("Cerrar"),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.group_add),
                    label: const Text("Crear grupo"),
                  ),
          ],
        ),
      ),
    );
  }
}
