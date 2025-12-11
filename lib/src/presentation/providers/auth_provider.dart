import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../services/auth_service.dart';
import '../../domain/entities/user.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).userChanges;
});

final currentUserProvider = StateProvider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);

  // Cuando el authState emite un usuario, lo guardamos
  return authState.asData?.value;
});
