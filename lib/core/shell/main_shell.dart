import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../features/accounts/pages/accounts_page.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/widgets/account_menu.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/products/pages/inventory_page.dart';
import '../../features/reports/pages/reports_page.dart';
import '../../features/sales/pages/pos_page.dart';
import '../../features/sales/pages/sales_history_page.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  static const _adminTabs = [
    (icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: 'Inicio'),
    (icon: Icons.point_of_sale_outlined, selected: Icons.point_of_sale, label: 'Vender'),
    (icon: Icons.inventory_2_outlined, selected: Icons.inventory_2, label: 'Inventario'),
    (icon: Icons.receipt_long_outlined, selected: Icons.receipt_long, label: 'Cuentas'),
    (icon: Icons.history_outlined, selected: Icons.history, label: 'Ventas'),
    (icon: Icons.bar_chart_outlined, selected: Icons.bar_chart, label: 'Reportes'),
  ];

  static const _cashierTabs = [
    (icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: 'Inicio'),
    (icon: Icons.point_of_sale_outlined, selected: Icons.point_of_sale, label: 'Vender'),
    (icon: Icons.history_outlined, selected: Icons.history, label: 'Ventas'),
  ];

  void _select(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);
    final tabs = isAdmin ? _adminTabs : _cashierTabs;
    final index = _index.clamp(0, tabs.length - 1);
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    final pages = isAdmin
        ? <Widget>[
            DashboardPage(
              onSell: () => _select(1),
              onInventory: () => _select(2),
              onAccounts: () => _select(3),
              onSales: () => _select(4),
              onReports: () => _select(5),
            ),
            const POSPage(),
            const InventoryPage(),
            const AccountsPage(),
            const SalesHistoryPage(),
            const ReportsPage(embedded: true),
          ]
        : <Widget>[
            DashboardPage(
              onSell: () => _select(1),
              onSales: () => _select(2),
            ),
            const POSPage(),
            const SalesHistoryPage(),
          ];

    if (isTablet) {
      return Scaffold(
        appBar: _buildAppBar(context, isAdmin),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              backgroundColor: AppColors.surfaceDark,
              indicatorColor: AppColors.primaryContainer,
              selectedIconTheme: const IconThemeData(
                color: AppColors.primary,
              ),
              unselectedIconTheme: const IconThemeData(
                color: AppColors.textHint,
              ),
              selectedLabelTextStyle: const TextStyle(
                color: AppColors.primaryLight,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: AppColors.textHint,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              leading: const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.lg),
                child: _RailLogo(),
              ),
              destinations: [
                for (final tab in tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selected),
                    label: Text(tab.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, color: AppColors.outlineVariant),
            Expanded(child: IndexedStack(index: index, children: pages)),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(context, isAdmin),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _select,
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selected),
              label: tab.label,
            ),
        ],
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, bool isAdmin) {
    return AppBar(
      title: null,
      centerTitle: false,
      actions: [
        if (isAdmin)
          IconButton(
            tooltip: 'Ajustes',
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        const AccountMenu(),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}

class _RailLogo extends StatelessWidget {
  const _RailLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: const Text(
        'N',
        style: TextStyle(
          color: AppColors.onPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 24,
        ),
      ),
    );
  }
}
