import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/pin_hasher.dart';
import '../models/app_user.dart';

class AuthState {
  const AuthState({
    this.loading = true,
    this.enabled = false,
    this.users = const [],
    this.user,
  });

  final bool loading;
  final bool enabled;
  final List<AppUser> users;
  final AppUser? user;

  bool get locked => enabled && user == null;

  bool get isAdmin => !enabled || (user?.isAdmin ?? false);

  AuthState copyWith({
    bool? loading,
    bool? enabled,
    List<AppUser>? users,
    AppUser? user,
    bool clearUser = false,
  }) {
    return AuthState(
      loading: loading ?? this.loading,
      enabled: enabled ?? this.enabled,
      users: users ?? this.users,
      user: clearUser ? null : (user ?? this.user),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
      return AuthController(ref.watch(authRepositoryProvider));
    });

final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider).isAdmin;
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authControllerProvider).user;
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  Future<void> start() async {
    var enabled = await _repository.isEnabled();
    var users = await _repository.listUsers(includeInactive: true);

    // Si quedó activado pero sin usuarios activos, no bloquear la app.
    if (enabled && users.every((user) => !user.active)) {
      await _repository.setEnabled(false);
      enabled = false;
    }

    SessionStore.user = null;
    if (!mounted) return;
    state = AuthState(
      loading: false,
      enabled: enabled,
      users: users,
      user: null,
    );
  }

  Future<bool> signIn(String userId, String pin) async {
    final user = await _repository.verifyPin(userId, pin);
    if (user == null) return false;
    SessionStore.user = user;
    if (!mounted) return true;
    state = state.copyWith(user: user);
    return true;
  }

  void lock() {
    SessionStore.user = null;
    state = state.copyWith(clearUser: true);
  }

  Future<String> setupAdminAndEnable({
    required String name,
    required String pin,
  }) async {
    final admin = await _repository.createUser(
      name: name,
      pin: pin,
      role: UserRoles.admin,
    );
    final code = PinHasher.generateRecoveryCode();
    await _repository.setRecoveryCode(code);
    await _repository.setEnabled(true);

    SessionStore.user = admin;
    await refreshUsers(keepUser: admin);
    if (mounted) state = state.copyWith(enabled: true, user: admin);
    return code;
  }

  /// Activa el modo equipo cuando ya existen usuarios: deja la app bloqueada
  /// para que cada quien entre con su PIN.
  Future<void> enableWithExistingUsers() async {
    final users = await _repository.listUsers();
    if (users.isEmpty) {
      throw const AuthException(
        'No hay usuarios activos. Crea o activa un usuario primero.',
      );
    }
    await _repository.setEnabled(true);
    SessionStore.user = null;
    if (!mounted) return;
    state = state.copyWith(enabled: true, users: users, clearUser: true);
  }

  Future<void> disable() async {
    await _repository.setEnabled(false);
    SessionStore.user = null;
    if (!mounted) return;
    state = state.copyWith(enabled: false, clearUser: true);
  }

  Future<void> refreshUsers({AppUser? keepUser}) async {
    final users = await _repository.listUsers(includeInactive: true);
    final active = users.where((user) => user.active).toList();

    final currentId = keepUser?.id ?? state.user?.id;
    AppUser? current;
    if (currentId != null) {
      for (final user in active) {
        if (user.id == currentId) current = user;
      }
    }

    if (current != null) {
      SessionStore.user = current;
    } else if (state.user != null) {
      SessionStore.user = null;
    }

    if (!mounted) return;
    state = state.copyWith(
      users: users,
      user: current,
      clearUser: current == null && state.user != null,
    );
  }

  Future<AppUser> addUser({
    required String name,
    required String pin,
    required String role,
  }) async {
    final user = await _repository.createUser(
      name: name,
      pin: pin,
      role: role,
    );
    await refreshUsers();
    return user;
  }

  Future<void> updateUser({
    required String id,
    required String name,
    required String role,
    String? pin,
  }) async {
    await _repository.updateUser(
      id: id,
      name: name,
      role: role,
      pin: pin,
    );
    await refreshUsers();
  }

  Future<void> setActive(String id, bool active) async {
    await _repository.setActive(id, active);
    await refreshUsers();
  }

  Future<void> resetPinWithRecovery({
    required String adminId,
    required String recoveryCode,
    required String newPin,
  }) async {
    final valid = await _repository.verifyRecoveryCode(recoveryCode);
    if (!valid) {
      throw const AuthException('Código de recuperación incorrecto');
    }
    await _repository.resetPin(adminId, newPin);
  }

  Future<bool> hasRecoveryCode() => _repository.hasRecoveryCode();

  Future<String> regenerateRecoveryCode() async {
    final code = PinHasher.generateRecoveryCode();
    await _repository.setRecoveryCode(code);
    return code;
  }
}
