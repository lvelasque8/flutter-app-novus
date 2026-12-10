import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/atoms/app_badge.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_card.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../data/auth_repository.dart';
import '../models/app_permission.dart';
import '../models/app_user.dart';
import '../providers/auth_providers.dart';
import 'user_permissions_page.dart';

class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final users = auth.users;
    final canManage =
        !auth.enabled ||
        AppPermissions.can(auth.user, AppPermissions.usersManage);

    if (!canManage) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Usuarios y PIN'),
          centerTitle: false,
        ),
        body: const Center(
          child: AppText(
            'No tienes permiso para gestionar usuarios.',
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios y PIN'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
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
                            const Expanded(
                              child: AppText(
                                'Equipo del negocio',
                                variant: AppTextVariant.titleLarge,
                              ),
                            ),
                            AppButton(
                              'Nuevo usuario',
                              icon: Icons.person_add_alt_1,
                              onPressed: () => _openDialog(context, ref),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const AppText(
                          'Cada persona entra con su PIN. Las ventas y la caja '
                          'quedan asociadas a quien las registra.',
                          variant: AppTextVariant.bodySmall,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const AppText(
                          'Roles base: Administrador (acceso completo) y '
                          'Cajero (vender, su historial y caja). Los permisos '
                          'de cada usuario se pueden ajustar con el botón de '
                          'ajustes.',
                          variant: AppTextVariant.caption,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (users.isEmpty)
                          const AppText(
                            'Todavía no hay usuarios.',
                            color: AppColors.textSecondary,
                          )
                        else
                          for (final user in users)
                            _UserRow(
                              user: user,
                              isCurrent: auth.user?.id == user.id,
                              onEdit: () => _openDialog(
                                context,
                                ref,
                                user: user,
                              ),
                              onPermissions: () =>
                                  Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (context) =>
                                      UserPermissionsPage(user: user),
                                ),
                              ),
                              onToggle: (active) => _toggle(
                                context,
                                ref,
                                user,
                                active,
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const AppText(
                    'Debe quedar al menos un administrador activo. El PIN '
                    'tiene de 4 a 6 dígitos.',
                    variant: AppTextVariant.caption,
                    color: AppColors.textHint,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
    bool active,
  ) async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .setActive(user.id, active);
    } on AuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _openDialog(
    BuildContext context,
    WidgetRef ref, {
    AppUser? user,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _UserDialog(
        user: user,
        onSave: (name, role, pin) async {
          final controller = ref.read(authControllerProvider.notifier);
          if (user == null) {
            await controller.addUser(name: name, pin: pin!, role: role);
          } else {
            await controller.updateUser(
              id: user.id,
              name: name,
              role: role,
              pin: pin,
            );
          }
        },
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({
    required this.user,
    required this.isCurrent,
    required this.onEdit,
    required this.onPermissions,
    required this.onToggle,
  });

  final AppUser user;
  final bool isCurrent;
  final VoidCallback onEdit;
  final VoidCallback onPermissions;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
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
                Row(
                  children: [
                    Flexible(
                      child: AppText(
                        user.name,
                        variant: AppTextVariant.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: AppSpacing.sm),
                      const AppBadge(
                        'Tú',
                        variant: AppBadgeVariant.primary,
                        size: AppBadgeSize.small,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    AppBadge(
                      UserRoles.label(user.role),
                      variant: user.isAdmin
                          ? AppBadgeVariant.secondary
                          : AppBadgeVariant.outline,
                      size: AppBadgeSize.small,
                    ),
                    if (!user.active)
                      const AppBadge(
                        'Inactivo',
                        variant: AppBadgeVariant.error,
                        size: AppBadgeSize.small,
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Permisos',
            onPressed: onPermissions,
            icon: const Icon(Icons.tune_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Editar',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
          if (isCurrent)
            const SizedBox(width: 51)
          else
            Switch(
              value: user.active,
              onChanged: onToggle,
            ),
        ],
      ),
    );
  }
}

class _UserDialog extends StatefulWidget {
  const _UserDialog({required this.user, required this.onSave});

  final AppUser? user;
  final Future<void> Function(String name, String role, String? pin) onSave;

  @override
  State<_UserDialog> createState() => _UserDialogState();
}

class _UserDialogState extends State<_UserDialog> {
  late final TextEditingController _name;
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  late String _role;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.user?.name ?? '');
    _role = widget.user?.role ?? UserRoles.cashier;
  }

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isNew = widget.user == null;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Escribe el nombre');
      return;
    }

    final pin = _pin.text.trim();
    if (isNew && pin.isEmpty) {
      setState(() => _error = 'Escribe un PIN de 4 a 6 dígitos');
      return;
    }
    if (pin.isNotEmpty && pin != _confirm.text.trim()) {
      setState(() => _error = 'Los PIN no coinciden');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.onSave(
        _name.text.trim(),
        _role,
        pin.isEmpty ? null : pin,
      );
      if (mounted) Navigator.pop(context);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.user == null;
    return AlertDialog(
      title: Text(isNew ? 'Nuevo usuario' : 'Editar usuario'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Nombre',
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofocus: true,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Rol'),
              items: [
                for (final role in UserRoles.all)
                  DropdownMenuItem(
                    value: role,
                    child: Text(UserRoles.label(role)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: isNew ? 'PIN (4 a 6 dígitos)' : 'Nuevo PIN (opcional)',
              controller: _pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: 'Repetir PIN',
              controller: _confirm,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AppText(
                _error!,
                variant: AppTextVariant.caption,
                color: AppColors.error,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Guardando...' : 'Guardar'),
        ),
      ],
    );
  }
}
