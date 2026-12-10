import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../features/accounts/pages/accounts_page.dart';
import '../../features/auth/models/app_permission.dart';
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

  void _select(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final canSell = ref.watch(canProvider(AppPermissions.salesCreate));
    final canInventory = ref.watch(canProvider(AppPermissions.inventoryView));
    final canAccounts = ref.watch(canProvider(AppPermissions.accountsView));
    final canSalesHistory = ref.watch(
      canProvider(AppPermissions.salesHistory),
    );
    final canReports = ref.watch(canProvider(AppPermissions.reportsView));
    final canSettings = ref.watch(
      canProvider(AppPermissions.settingsManage),
    );

    final keys = <String>[
      'home',
      if (canSell) 'sell',
      if (canInventory) 'inventory',
      if (canAccounts) 'accounts',
      if (canSalesHistory) 'sales',
      if (canReports) 'reports',
    ];
    int at(String key) => keys.indexOf(key);
    final index = _index.clamp(0, keys.length - 1);
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    final pages = <Widget>[
      DashboardPage(
        onSell: canSell ? () => _select(at('sell')) : null,
        onInventory: canInventory ? () => _select(at('inventory')) : null,
        onAccounts: canAccounts ? () => _select(at('accounts')) : null,
        onSales: canSalesHistory ? () => _select(at('sales')) : null,
        onReports: canReports ? () => _select(at('reports')) : null,
      ),
      if (canSell) const POSPage(),
      if (canInventory) const InventoryPage(),
      if (canAccounts) const AccountsPage(),
      if (canSalesHistory) const SalesHistoryPage(),
      if (canReports) const ReportsPage(embedded: true),
    ];

    if (isTablet) {
      return Scaffold(
        appBar: _buildAppBar(context, canSettings),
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
                for (final key in keys)
                  NavigationRailDestination(
                    icon: Icon(_tabFor(key).icon),
                    selectedIcon: Icon(_tabFor(key).selected),
                    label: Text(_tabFor(key).label),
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
      appBar: _buildAppBar(context, canSettings),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _select,
        destinations: [
          for (final key in keys)
            NavigationDestination(
              icon: Icon(_tabFor(key).icon),
              selectedIcon: Icon(_tabFor(key).selected),
              label: _tabFor(key).label,
            ),
        ],
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, bool canSettings) {
    return AppBar(
      title: null,
      centerTitle: false,
      actions: [
        if (canSettings)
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

  ({IconData icon, IconData selected, String label}) _tabFor(String key) {
    switch (key) {
      case 'sell':
        return (
          icon: Icons.point_of_sale_outlined,
          selected: Icons.point_of_sale,
          label: 'Vender',
        );
      case 'inventory':
        return (
          icon: Icons.inventory_2_outlined,
          selected: Icons.inventory_2,
          label: 'Inventario',
        );
      case 'accounts':
        return (
          icon: Icons.receipt_long_outlined,
          selected: Icons.receipt_long,
          label: 'Cuentas',
        );
      case 'sales':
        return (
          icon: Icons.history_outlined,
          selected: Icons.history,
          label: 'Ventas',
        );
      case 'reports':
        return (
          icon: Icons.bar_chart_outlined,
          selected: Icons.bar_chart,
          label: 'Reportes',
        );
      default:
        return (
          icon: Icons.dashboard_outlined,
          selected: Icons.dashboard,
          label: 'Inicio',
        );
    }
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
