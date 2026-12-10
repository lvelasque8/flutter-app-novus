import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/auth/models/app_permission.dart';
import '../../features/auth/models/app_user.dart';
import '../../shared/widgets/atoms/app_badge.dart';
import '../../shared/widgets/atoms/app_card.dart';
import '../../shared/widgets/atoms/app_text.dart';
import '../data/admin_repository.dart';
import '../widgets/admin_common.dart';

class AdminTeamPage extends StatelessWidget {
  const AdminTeamPage({super.key, required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    final users = [...data.users]
      ..sort((a, b) {
        if (a.isAdmin != b.isAdmin) return a.isAdmin ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    final admins = users.where((user) => user.isAdmin).length;
    final cashiers = users.length - admins;
    final active = users.where((user) => user.active).length;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const AdminSectionHeader(
          title: 'Equipo',
          subtitle: 'Usuarios, roles y permisos sincronizados desde la tablet',
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720 ? 3 : 1;
            const spacing = AppSpacing.md;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    label: 'Usuarios',
                    value: '${users.length}',
                    detail: '$active activos',
                    icon: Icons.group_outlined,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    label: 'Administradores',
                    value: '$admins',
                    detail: 'Acceso completo',
                    color: AppColors.primary,
                    icon: Icons.admin_panel_settings_outlined,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    label: 'Cajeros',
                    value: '$cashiers',
                    detail: 'Permisos ajustables',
                    color: AppColors.tertiary,
                    icon: Icons.point_of_sale_outlined,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        if (users.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: AdminEmpty(
              message: 'Todavía no hay usuarios sincronizados.\n'
                  'Conecta y sincroniza la tablet, y asegúrate de haber '
                  'ejecutado la migración de equipo en Supabase.',
              icon: Icons.group_outlined,
            ),
          )
        else ...[
          for (final user in users)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _UserPermissionsCard(user: user),
            ),
          const SizedBox(height: AppSpacing.sm),
          const AppText(
            'Roles base: Administrador tiene todo; Cajero puede vender, ver '
            'su historial y usar caja. Los permisos personalizados se marcan '
            'como “Ajustado”.',
            variant: AppTextVariant.caption,
            color: AppColors.textHint,
          ),
        ],
      ],
    );
  }
}

class _UserPermissionsCard extends StatelessWidget {
  const _UserPermissionsCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final groups = <String>[];
    for (final permission in AppPermissions.all) {
      if (!groups.contains(permission.group)) groups.add(permission.group);
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: user.isAdmin
                    ? AppColors.primaryContainer
                    : AppColors.tertiaryContainer,
                child: Text(
                  user.initials,
                  style: TextStyle(
                    color: user.isAdmin
                        ? AppColors.onPrimaryContainer
                        : AppColors.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      user.name,
                      variant: AppTextVariant.titleMedium,
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: 4,
                      children: [
                        AppBadge(
                          UserRoles.label(user.role),
                          variant: user.isAdmin
                              ? AppBadgeVariant.primary
                              : AppBadgeVariant.outline,
                          size: AppBadgeSize.small,
                        ),
                        if (user.active)
                          const AppBadge(
                            'Activo',
                            variant: AppBadgeVariant.success,
                            size: AppBadgeSize.small,
                          )
                        else
                          const AppBadge(
                            'Inactivo',
                            variant: AppBadgeVariant.error,
                            size: AppBadgeSize.small,
                          ),
                        if (user.hasCustomPermissions)
                          const AppBadge(
                            'Ajustado',
                            variant: AppBadgeVariant.warning,
                            size: AppBadgeSize.small,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          for (final group in groups)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _PermissionGroup(user: user, group: group),
            ),
        ],
      ),
    );
  }
}

class _PermissionGroup extends StatelessWidget {
  const _PermissionGroup({required this.user, required this.group});

  final AppUser user;
  final String group;

  @override
  Widget build(BuildContext context) {
    final granted = AppPermissions.all
        .where(
          (permission) =>
              permission.group == group && AppPermissions.can(user, permission.key),
        )
        .toList();
    final narrow = MediaQuery.sizeOf(context).width < 640;

    final label = AppText(
      group,
      variant: AppTextVariant.caption,
      color: AppColors.textSecondary,
    );
    final content = granted.isEmpty
        ? const AppText(
            'Sin acceso',
            variant: AppTextVariant.caption,
            color: AppColors.textHint,
          )
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final permission in granted)
                _PermissionChip(label: permission.label),
            ],
          );

    if (narrow) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label,
            const SizedBox(height: 4),
            content,
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 160, child: label),
        Expanded(child: content),
      ],
    );
  }
}

class _PermissionChip extends StatelessWidget {
  const _PermissionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primaryContainer),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check,
            size: 12,
            color: AppColors.primaryLight,
          ),
          const SizedBox(width: 4),
          AppText(
            label,
            variant: AppTextVariant.caption,
            color: AppColors.primaryLight,
          ),
        ],
      ),
    );
  }
}
