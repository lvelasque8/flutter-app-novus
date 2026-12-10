import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/atoms/app_badge.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_card.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../data/auth_repository.dart';
import '../models/app_permission.dart';
import '../pages/users_page.dart';
import '../providers/auth_providers.dart';

class TeamSettingsCard extends ConsumerWidget {
  const TeamSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final activeUsers = auth.users.where((user) => user.active).toList();
    final canManageUsers =
        !auth.enabled ||
        AppPermissions.can(auth.user, AppPermissions.usersManage);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: AppText(
                  'Usuarios y PIN',
                  variant: AppTextVariant.titleLarge,
                ),
              ),
              AppBadge(
                auth.enabled ? 'Activado' : 'Desactivado',
                variant: auth.enabled
                    ? AppBadgeVariant.success
                    : AppBadgeVariant.outline,
                size: AppBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(
            auth.enabled
                ? 'Cada persona entra con su PIN. Los cajeros solo ven Vender, '
                      'su historial y Caja; el administrador ve todo.'
                : 'Actívalo si varias personas usan la tablet. Los cajeros '
                      'tendrán acceso limitado y cada venta quedará a nombre '
                      'de quien la registró.',
            variant: AppTextVariant.bodySmall,
            color: AppColors.textSecondary,
          ),
          if (auth.enabled) ...[
            const SizedBox(height: AppSpacing.sm),
            AppText(
              '${activeUsers.length} '
              '${activeUsers.length == 1 ? 'usuario activo' : 'usuarios activos'}',
              variant: AppTextVariant.caption,
              color: AppColors.textHint,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (!auth.enabled)
            AppButton(
              'Activar usuarios',
              icon: Icons.group_outlined,
              onPressed: () => _enable(context, ref),
            )
          else if (!canManageUsers)
            const AppText(
              'Solo un usuario con permiso de “Gestionar usuarios” puede '
              'cambiar el equipo.',
              variant: AppTextVariant.caption,
              color: AppColors.textHint,
            )
          else
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                AppButton(
                  'Gestionar usuarios',
                  icon: Icons.manage_accounts_outlined,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const UsersPage(),
                    ),
                  ),
                ),
                AppButton(
                  'Nuevo código de recuperación',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.key_outlined,
                  onPressed: () => _regenerateCode(context, ref),
                ),
                TextButton(
                  onPressed: () => _disable(context, ref),
                  child: const Text('Desactivar usuarios'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _enable(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authControllerProvider);
    if (auth.users.isEmpty) {
      await _createAdminAndEnable(context, ref);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Activar usuarios'),
        content: const Text(
          'La app se bloqueará y cada persona entrará con su PIN. '
          'Asegúrate de recordar el PIN de administrador.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Activar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(authControllerProvider.notifier)
          .enableWithExistingUsers();
      if (context.mounted) context.go(AppRoutes.home);
    } on AuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _createAdminAndEnable(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final data = await showDialog<_AdminSetupData>(
      context: context,
      builder: (context) => const _AdminSetupDialog(),
    );
    if (data == null) return;

    try {
      final code = await ref
          .read(authControllerProvider.notifier)
          .setupAdminAndEnable(name: data.name, pin: data.pin);
      if (!context.mounted) return;
      await _showRecoveryCode(context, code);
    } on AuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _regenerateCode(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo código de recuperación'),
        content: const Text(
          'El código anterior dejará de funcionar. Guarda el nuevo en un '
          'lugar seguro.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Generar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final code = await ref
        .read(authControllerProvider.notifier)
        .regenerateRecoveryCode();
    if (context.mounted) await _showRecoveryCode(context, code);
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desactivar usuarios'),
        content: const Text(
          'La tablet dejará de pedir PIN. Los usuarios y el historial de '
          'ventas se conservan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(authControllerProvider.notifier).disable();
    if (context.mounted) context.go(AppRoutes.home);
  }

  Future<void> _showRecoveryCode(BuildContext context, String code) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guarda este código'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText(
              'Si olvidas el PIN de administrador, este código te permite '
              'recuperar el acceso. No se volverá a mostrar.',
              variant: AppTextVariant.bodySmall,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: SelectableText(
                code,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Código copiado')),
              );
            },
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: const Text('Copiar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ya lo guardé'),
          ),
        ],
      ),
    );
  }
}

class _AdminSetupData {
  const _AdminSetupData({required this.name, required this.pin});

  final String name;
  final String pin;
}

class _AdminSetupDialog extends StatefulWidget {
  const _AdminSetupDialog();

  @override
  State<_AdminSetupDialog> createState() => _AdminSetupDialogState();
}

class _AdminSetupDialogState extends State<_AdminSetupDialog> {
  final _name = TextEditingController(text: 'Administrador');
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final pin = _pin.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Escribe el nombre del administrador');
      return;
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      setState(() => _error = 'El PIN debe tener de 4 a 6 dígitos');
      return;
    }
    if (pin != _confirm.text.trim()) {
      setState(() => _error = 'Los PIN no coinciden');
      return;
    }
    Navigator.pop(context, _AdminSetupData(name: name, pin: pin));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Crear administrador'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText(
              'Este usuario verá todo y podrá administrar el negocio.',
              variant: AppTextVariant.bodySmall,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nombre',
              controller: _name,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'PIN (4 a 6 dígitos)',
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Crear y activar'),
        ),
      ],
    );
  }
}
