import 'app_user.dart';

/// Catálogo de permisos que se pueden asignar por usuario.
class AppPermissions {
  AppPermissions._();

  // Ventas
  static const String salesCreate = 'sales.create';
  static const String salesHistory = 'sales.history';
  static const String salesViewAll = 'sales.viewAll';
  static const String salesReturns = 'sales.returns';
  static const String salesCancel = 'sales.cancel';

  // Caja
  static const String cashUse = 'cash.use';
  static const String cashViewAll = 'cash.viewAll';

  // Inventario
  static const String inventoryView = 'inventory.view';
  static const String inventoryEdit = 'inventory.edit';

  // Cuentas por cobrar
  static const String accountsView = 'accounts.view';
  static const String accountsManage = 'accounts.manage';

  // Reportes
  static const String reportsView = 'reports.view';

  // Administración
  static const String settingsManage = 'settings.manage';
  static const String usersManage = 'users.manage';

  static const List<AppPermission> all = [
    AppPermission(
      key: salesCreate,
      group: 'Ventas',
      label: 'Vender',
      description: 'Crear ventas y cobrar.',
    ),
    AppPermission(
      key: salesHistory,
      group: 'Ventas',
      label: 'Ver historial de ventas',
      description: 'Consultar las ventas registradas.',
    ),
    AppPermission(
      key: salesViewAll,
      group: 'Ventas',
      label: 'Ver ventas de todos',
      description: 'Ver el historial completo, no solo el propio.',
    ),
    AppPermission(
      key: salesReturns,
      group: 'Ventas',
      label: 'Devolver productos',
      description: 'Registrar devoluciones parciales y reponer stock.',
    ),
    AppPermission(
      key: salesCancel,
      group: 'Ventas',
      label: 'Anular ventas',
      description: 'Anular una venta y reponer el stock.',
    ),
    AppPermission(
      key: cashUse,
      group: 'Caja',
      label: 'Usar caja',
      description: 'Abrir y cerrar turnos de caja.',
    ),
    AppPermission(
      key: cashViewAll,
      group: 'Caja',
      label: 'Ver caja de todos',
      description: 'Ver cierres de otros usuarios y cerrar sus turnos.',
    ),
    AppPermission(
      key: inventoryView,
      group: 'Inventario',
      label: 'Ver inventario',
      description: 'Consultar productos, precios y stock.',
    ),
    AppPermission(
      key: inventoryEdit,
      group: 'Inventario',
      label: 'Editar inventario',
      description: 'Crear, editar e importar productos.',
    ),
    AppPermission(
      key: accountsView,
      group: 'Cuentas por cobrar',
      label: 'Ver cuentas',
      description: 'Consultar fiados, saldos y vencimientos.',
    ),
    AppPermission(
      key: accountsManage,
      group: 'Cuentas por cobrar',
      label: 'Gestionar cuentas',
      description: 'Registrar abonos, clientes y recordatorios.',
    ),
    AppPermission(
      key: reportsView,
      group: 'Reportes',
      label: 'Ver reportes',
      description: 'Consultar ventas, métodos de pago y productos.',
    ),
    AppPermission(
      key: settingsManage,
      group: 'Administración',
      label: 'Administrar ajustes',
      description: 'Datos del negocio, pagos, impresora y respaldos.',
    ),
    AppPermission(
      key: usersManage,
      group: 'Administración',
      label: 'Gestionar usuarios',
      description: 'Crear usuarios, roles y permisos.',
    ),
  ];

  static Map<String, bool> defaultsFor(String role) {
    final defaults = {for (final permission in all) permission.key: false};
    if (role == UserRoles.admin) {
      for (final permission in all) {
        defaults[permission.key] = true;
      }
      return defaults;
    }

    defaults[salesCreate] = true;
    defaults[salesHistory] = true;
    defaults[cashUse] = true;
    return defaults;
  }

  static bool can(AppUser? user, String key) {
    if (user == null) return false;
    return user.permissions[key] ??
        defaultsFor(user.role)[key] ??
        false;
  }

  /// Permisos efectivos, resolviendo los que no tengan valor explícito.
  static Map<String, bool> resolved(AppUser user) {
    return {
      for (final permission in all)
        permission.key: can(user, permission.key),
    };
  }
}

class AppPermission {
  const AppPermission({
    required this.key,
    required this.group,
    required this.label,
    required this.description,
  });

  final String key;
  final String group;
  final String label;
  final String description;
}

extension AppUserPermissions on AppUser {
  bool can(String permission) => AppPermissions.can(this, permission);

  bool get hasCustomPermissions => permissions.isNotEmpty;
}
