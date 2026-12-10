import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../models/app_permission.dart';
import '../models/app_user.dart';
import 'pin_hasher.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  static const _uuid = Uuid();

  Future<bool> isEnabled() async {
    final value = await AppDatabase.instance.getSetting('auth_enabled');
    return value == '1';
  }

  Future<void> setEnabled(bool enabled) async {
    await AppDatabase.instance.setSetting(
      'auth_enabled',
      enabled ? '1' : '0',
    );
  }

  Future<List<AppUser>> listUsers({bool includeInactive = false}) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: includeInactive ? null : 'active = 1',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(AppUser.fromMap).toList();
  }

  Future<AppUser?> getById(String id) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<AppUser> createUser({
    required String name,
    required String pin,
    required String role,
    Map<String, bool> permissions = const {},
  }) async {
    final cleanName = _validateName(name);
    final cleanPin = _validatePin(pin);
    _validateRole(role);

    final now = DateTime.now();
    final id = _uuid.v4();
    final salt = PinHasher.generateSalt();
    final db = await AppDatabase.instance.database;
    await db.insert('users', {
      'id': id,
      'name': cleanName,
      'pin_hash': PinHasher.hash(cleanPin, salt),
      'pin_salt': salt,
      'role': role,
      'permissions': jsonEncode(_cleanPermissions(permissions)),
      'active': 1,
      'created_at': now.toIso8601String(),
    });

    return AppUser(
      id: id,
      name: cleanName,
      role: role,
      active: true,
      createdAt: now,
      permissions: _cleanPermissions(permissions),
    );
  }

  Future<void> updatePermissions(
    String userId,
    Map<String, bool> permissions,
  ) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {'permissions': jsonEncode(_cleanPermissions(permissions))},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Map<String, bool> _cleanPermissions(Map<String, bool> permissions) {
    final known = {for (final permission in AppPermissions.all) permission.key};
    return {
      for (final entry in permissions.entries)
        if (known.contains(entry.key)) entry.key: entry.value,
    };
  }

  Future<void> updateUser({
    required String id,
    required String name,
    required String role,
    String? pin,
  }) async {
    final cleanName = _validateName(name);
    _validateRole(role);

    final current = await getById(id);
    if (current == null) throw const AuthException('Usuario no encontrado');

    if (current.isAdmin &&
        role != UserRoles.admin &&
        current.active &&
        await _activeAdmins(excludeId: id) == 0) {
      throw const AuthException(
        'Debe quedar al menos un administrador activo',
      );
    }

    final values = <String, Object?>{
      'name': cleanName,
      'role': role,
    };

    if (pin != null && pin.trim().isNotEmpty) {
      final cleanPin = _validatePin(pin);
      final salt = PinHasher.generateSalt();
      values['pin_hash'] = PinHasher.hash(cleanPin, salt);
      values['pin_salt'] = salt;
    }

    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setActive(String id, bool active) async {
    final user = await getById(id);
    if (user == null) throw const AuthException('Usuario no encontrado');

    if (!active && user.isAdmin && await _activeAdmins(excludeId: id) == 0) {
      throw const AuthException(
        'Debe quedar al menos un administrador activo',
      );
    }

    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {'active': active ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<AppUser?> verifyPin(String userId, String pin) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: 'id = ? AND active = 1',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final salt = (row['pin_salt'] as String?) ?? '';
    final hash = (row['pin_hash'] as String?) ?? '';
    if (!PinHasher.verify(pin, salt, hash)) return null;
    return AppUser.fromMap(row);
  }

  Future<void> resetPin(String userId, String pin) async {
    final cleanPin = _validatePin(pin);
    final salt = PinHasher.generateSalt();
    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {
        'pin_hash': PinHasher.hash(cleanPin, salt),
        'pin_salt': salt,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> activeAdmins() => _activeAdmins();

  Future<int> _activeAdmins({String? excludeId}) async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM users "
      "WHERE role = ? AND active = 1${excludeId == null ? '' : ' AND id != ?'}",
      [
        UserRoles.admin,
        if (excludeId != null) excludeId,
      ],
    );
    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<bool> hasRecoveryCode() async {
    final hash = await AppDatabase.instance.getSetting('recovery_code_hash');
    return hash.isNotEmpty;
  }

  Future<void> setRecoveryCode(String code) async {
    final salt = PinHasher.generateSalt();
    await AppDatabase.instance.setSettings({
      'recovery_code_salt': salt,
      'recovery_code_hash': PinHasher.hashRecoveryCode(code, salt),
    });
  }

  Future<bool> verifyRecoveryCode(String code) async {
    final salt = await AppDatabase.instance.getSetting('recovery_code_salt');
    final hash = await AppDatabase.instance.getSetting('recovery_code_hash');
    if (salt.isEmpty || hash.isEmpty) return false;
    return PinHasher.verify(
      PinHasher.normalizeRecoveryCode(code),
      salt,
      hash,
    );
  }

  String _validateName(String value) {
    final name = value.trim();
    if (name.isEmpty) {
      throw const AuthException('Escribe el nombre del usuario');
    }
    if (name.length > 40) {
      throw const AuthException('El nombre es demasiado largo');
    }
    return name;
  }

  String _validatePin(String value) {
    final pin = value.trim();
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      throw const AuthException('El PIN debe tener de 4 a 6 dígitos');
    }
    return pin;
  }

  void _validateRole(String role) {
    if (role != UserRoles.admin && role != UserRoles.cashier) {
      throw const AuthException('Rol inválido');
    }
  }
}
