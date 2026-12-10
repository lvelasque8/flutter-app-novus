import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novus/admin/data/admin_repository.dart';
import 'package:novus/admin/pages/admin_team_page.dart';
import 'package:novus/core/theme/app_theme.dart';
import 'package:novus/features/auth/models/app_permission.dart';
import 'package:novus/features/auth/models/app_user.dart';

void main() {
  testWidgets('muestra usuarios, roles y permisos efectivos', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final admin = AppUser(
      id: 'a1',
      name: 'Administrador',
      role: UserRoles.admin,
      active: true,
      createdAt: DateTime(2026, 12, 1),
    );
    final cashier = AppUser(
      id: 'c1',
      name: 'Cajera',
      role: UserRoles.cashier,
      active: true,
      createdAt: DateTime(2026, 12, 2),
      permissions: {AppPermissions.reportsView: true},
    );

    final data = AdminData(
      businessName: 'Kiosco De Oma',
      lastSyncAt: DateTime(2026, 12, 10),
      users: [admin, cashier],
      products: const [],
      customers: const [],
      sales: const [],
      accounts: const [],
      accountPayments: const [],
      cashSessions: const [],
      settings: const {},
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(body: AdminTeamPage(data: data)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cajera'), findsOneWidget);
    expect(find.text('Administrador'), findsWidgets);
    expect(find.text('Ajustado'), findsOneWidget);
    expect(find.text('Ver reportes'), findsWidgets);
    expect(find.text('Sin acceso'), findsNWidgets(3));
  });
}
