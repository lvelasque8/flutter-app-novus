import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/atoms/app_badge.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_card.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../models/app_permission.dart';
import '../models/app_user.dart';
import '../providers/auth_providers.dart';

class UserPermissionsPage extends ConsumerStatefulWidget {
  const UserPermissionsPage({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<UserPermissionsPage> createState() =>
      _UserPermissionsPageState();
}

class _UserPermissionsPageState extends ConsumerState<UserPermissionsPage> {
  late Map<String, bool> _values;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _values = AppPermissions.resolved(widget.user);
  }

  bool get _isCurrent =>
      ref.read(authControllerProvider).user?.id == widget.user.id;

  bool _locked(String key) {
    if (!_isCurrent) return false;
    return key == AppPermissions.settingsManage ||
        key == AppPermissions.usersManage;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updatePermissions(widget.user.id, _values);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text('Permisos de ${widget.user.name} actualizados'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>[];
    for (final permission in AppPermissions.all) {
      if (!groups.contains(permission.group)) groups.add(permission.group);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Permisos · ${widget.user.name}'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: widget.user.isAdmin
                                  ? AppColors.primaryContainer
                                  : AppColors.tertiaryContainer,
                              child: Text(
                                widget.user.initials,
                                style: TextStyle(
                                  color: widget.user.isAdmin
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
                                    widget.user.name,
                                    variant: AppTextVariant.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  AppBadge(
                                    UserRoles.label(widget.user.role),
                                    variant: widget.user.isAdmin
                                        ? AppBadgeVariant.primary
                                        : AppBadgeVariant.outline,
                                    size: AppBadgeSize.small,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const AppText(
                          'Activa o desactiva lo que esta persona puede hacer. '
                          'Los cambios se aplican cuando vuelva a iniciar '
                          'sesión; si eres tú, se aplican al guardar.',
                          variant: AppTextVariant.bodySmall,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final group in groups) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            group,
                            variant: AppTextVariant.titleMedium,
                          ),
                          const Divider(height: AppSpacing.lg),
                          for (final permission in AppPermissions.all
                              .where((item) => item.group == group))
                            _PermissionRow(
                              permission: permission,
                              value: _values[permission.key] ?? false,
                              locked: _locked(permission.key),
                              onChanged: (value) {
                                setState(
                                  () => _values[permission.key] = value,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      AppButton(
                        'Guardar permisos',
                        icon: Icons.save_outlined,
                        loading: _saving,
                        onPressed: _saving ? null : _save,
                      ),
                      AppButton(
                        'Usar permisos del rol',
                        variant: AppButtonVariant.secondary,
                        icon: Icons.restart_alt,
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                _values = AppPermissions.defaultsFor(
                                  widget.user.role,
                                );
                              }),
                      ),
                    ],
                  ),
                  if (_isCurrent) ...[
                    const SizedBox(height: AppSpacing.md),
                    const AppText(
                      'No puedes quitarte a ti mismo el acceso a Ajustes ni a '
                      'Usuarios, para evitar que te bloquees.',
                      variant: AppTextVariant.caption,
                      color: AppColors.textHint,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.permission,
    required this.value,
    required this.locked,
    required this.onChanged,
  });

  final AppPermission permission;
  final bool value;
  final bool locked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  permission.label,
                  variant: AppTextVariant.bodyMedium,
                ),
                AppText(
                  permission.description,
                  variant: AppTextVariant.caption,
                  color: AppColors.textSecondary,
                ),
                if (locked)
                  const AppText(
                    'Siempre activo para ti',
                    variant: AppTextVariant.caption,
                    color: AppColors.textHint,
                  ),
              ],
            ),
          ),
          Switch(
            value: locked ? true : value,
            onChanged: locked ? null : onChanged,
          ),
        ],
      ),
    );
  }
}
