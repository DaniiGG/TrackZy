import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/firestore_providers.dart';
import '../../providers/theme_provider.dart';
import '../../providers/button_color_provider.dart';
import '../groups/create_group_page.dart';
import '../groups/group_detail_page.dart';
import '../profile/athlete_profile_page.dart';
import '../../../domain/entities/group.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Stream<List<Group>>? groupsStream;
  bool showGroups = false;

  // 🔹 OPCIÓN DE COLOR DEL BOTÓN
  Widget _colorOption(
      WidgetRef ref, String label, Color color, Color selectedColor) {
    return GestureDetector(
      onTap: () {
        ref.read(buttonColorProvider.notifier).state = color;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selectedColor == color ? Colors.black : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selectedColor == color ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Usuario no encontrado")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inicio"),
        actions: [
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  final themeMode = ref.watch(themeModeProvider);
                  final buttonColor = ref.watch(buttonColorProvider);

                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🔹 Tema claro / oscuro
                        const Text(
                          'Tema de la app',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Radio<ThemeMode>(
                              value: ThemeMode.light,
                              groupValue: themeMode,
                              onChanged: (value) {
                                ref.read(themeModeProvider.notifier).state =
                                    ThemeMode.light;
                                Navigator.pop(context);
                              },
                            ),
                            const Text('Claro'),
                            const SizedBox(width: 24),
                            Radio<ThemeMode>(
                              value: ThemeMode.dark,
                              groupValue: themeMode,
                              onChanged: (value) {
                                ref.read(themeModeProvider.notifier).state =
                                    ThemeMode.dark;
                                Navigator.pop(context);
                              },
                            ),
                            const Text('Oscuro'),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // 🔹 Selección del color del botón
                        const Text(
                          'Color de los botones',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),

                        Wrap(
                          spacing: 16,
                          children: [
                            _colorOption(ref, 'Rojo', Colors.red, buttonColor),
                            _colorOption(ref, 'Azul', Colors.blue, buttonColor),
                            _colorOption(
                                ref, 'Verde', Colors.green, buttonColor),
                            _colorOption(
                                ref, 'Amarillo', const Color(0xFFFFD300),
                                buttonColor),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),

           IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await ref.read(authServiceProvider).logout();
            },
          ),
        ],
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null || user.photoUrl!.isEmpty
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Hola, ${user.name}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Editar perfil',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AthleteProfilePage(),
                      ),
                    );
                  },
                ),
              ],
            ),

            Text(
              user.role == 'coach' ? "Entrenador" : "Atleta",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 24),

            // 🔹 Botón crear grupo (solo coach)
            if (user.role == 'coach')
              ElevatedButton.icon(
                icon: const Icon(Icons.group_add),
                label: const Text("Crear grupo"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CreateGroupScreen()),
                  );
                },
              ),

            const SizedBox(height: 12),

            // 🔹 Botón ver grupos
            ElevatedButton.icon(
              icon: const Icon(Icons.list_alt),
              label: Text(
                user.role == 'coach'
                    ? "Ver mis grupos"
                    : "Ver mis equipos",
              ),
              onPressed: () {
                setState(() {
                  showGroups = true;
                  groupsStream = user.role == 'coach'
                      ? ref
                          .read(firestoreServiceProvider)
                          .getGroupsByCoach(user.uid)
                      : ref
                          .read(firestoreServiceProvider)
                          .getGroupsByAthlete(user.uid);
                });
              },
            ),

            const SizedBox(height: 24),

            // 🔹 Lista de grupos
            if (showGroups && groupsStream != null)
              Expanded(
                child: StreamBuilder<List<Group>>(
                  stream: groupsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }

                    final groups = snapshot.data ?? [];

                    if (groups.isEmpty) {
                      return const Center(
                          child: Text("No hay grupos disponibles"));
                    }

                    return ListView.builder(
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        final group = groups[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              group.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: user.role == 'coach'
                                ? Text("${group.athletes.length} atletas")
                                : FutureBuilder<DocumentSnapshot>(
                                    future: FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(group.coachId)
                                        .get(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const Text("Entrenador: ...");
                                      }
                                      if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                                        return Text("Entrenador: ${group.coachId}");
                                      }
                                      final data = snapshot.data!.data() as Map<String, dynamic>?;
                                      final name = data?['name'] ?? group.coachId;
                                      return Text("Entrenador: $name");
                                    },
                                  ),
                            trailing:
                                const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GroupDetailPage(group: group),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
