class UserRoles {
  UserRoles._();

  static const String admin = 'admin';
  static const String cashier = 'cajero';

  static String label(String role) =>
      role == admin ? 'Administrador' : 'Cajero';

  static const List<String> all = [admin, cashier];
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.active,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String role;
  final bool active;
  final DateTime createdAt;

  bool get isAdmin => role == UserRoles.admin;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'active': active ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      id: map['id'] as String,
      name: (map['name'] as String?) ?? '',
      role: (map['role'] as String?) ?? UserRoles.cashier,
      active: ((map['active'] as num?) ?? 1) == 1,
      createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// Guarda el usuario con sesión abierta para que las ventas y la caja
/// queden atribuidas sin pasar el usuario por cada pantalla.
class SessionStore {
  SessionStore._();

  static AppUser? user;

  static String? get userId => user?.id;
  static String? get userName => user?.name;
  static bool get isAdmin => user?.isAdmin ?? false;
}
