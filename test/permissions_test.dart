import 'package:flutter_test/flutter_test.dart';
import 'package:novus/features/auth/models/app_permission.dart';
import 'package:novus/features/auth/models/app_user.dart';

AppUser _user(String role, {Map<String, bool> permissions = const {}}) {
  return AppUser(
    id: 'u1',
    name: 'Prueba',
    role: role,
    active: true,
    createdAt: DateTime(2026, 12, 10),
    permissions: permissions,
  );
}

void main() {
  group('AppPermissions', () {
    test('el administrador tiene todo por defecto', () {
      final admin = _user(UserRoles.admin);
      for (final permission in AppPermissions.all) {
        expect(AppPermissions.can(admin, permission.key), isTrue);
      }
    });

    test('el cajero solo puede vender, ver su historial y usar caja', () {
      final cashier = _user(UserRoles.cashier);
      expect(AppPermissions.can(cashier, AppPermissions.salesCreate), isTrue);
      expect(AppPermissions.can(cashier, AppPermissions.salesHistory), isTrue);
      expect(AppPermissions.can(cashier, AppPermissions.cashUse), isTrue);
      expect(AppPermissions.can(cashier, AppPermissions.reportsView), isFalse);
      expect(AppPermissions.can(cashier, AppPermissions.inventoryEdit), isFalse);
      expect(AppPermissions.can(cashier, AppPermissions.usersManage), isFalse);
    });

    test('los permisos explícitos sobrescriben el rol', () {
      final cashier = _user(
        UserRoles.cashier,
        permissions: {AppPermissions.reportsView: true},
      );
      expect(AppPermissions.can(cashier, AppPermissions.reportsView), isTrue);
      expect(AppPermissions.can(cashier, AppPermissions.inventoryView), isFalse);

      final admin = _user(
        UserRoles.admin,
        permissions: {AppPermissions.inventoryEdit: false},
      );
      expect(AppPermissions.can(admin, AppPermissions.inventoryEdit), isFalse);
      expect(AppPermissions.can(admin, AppPermissions.settingsManage), isTrue);
    });

    test('sin usuario no hay permisos', () {
      expect(AppPermissions.can(null, AppPermissions.salesCreate), isFalse);
    });
  });

  group('AppUser permisos', () {
    test('guardan y leen el mapa desde la base', () {
      final user = _user(
        UserRoles.cashier,
        permissions: {
          AppPermissions.reportsView: true,
          AppPermissions.cashViewAll: true,
        },
      );
      final restored = AppUser.fromMap(user.toMap());
      expect(restored.permissions[AppPermissions.reportsView], isTrue);
      expect(restored.permissions[AppPermissions.cashViewAll], isTrue);
    });

    test('tolera permisos corruptos', () {
      final restored = AppUser.fromMap({
        'id': 'u1',
        'name': 'Prueba',
        'role': UserRoles.cashier,
        'active': 1,
        'permissions': 'no-json',
        'created_at': DateTime(2026, 12, 10).toIso8601String(),
      });
      expect(restored.permissions, isEmpty);
      expect(
        AppPermissions.can(restored, AppPermissions.salesCreate),
        isTrue,
      );
    });
  });
}
