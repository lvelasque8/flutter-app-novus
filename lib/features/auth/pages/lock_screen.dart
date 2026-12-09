import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/atoms/app_badge.dart';
import '../../../shared/widgets/atoms/app_card.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../../sales/providers/cart_provider.dart';
import '../../settings/providers/settings_providers.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';
import '../providers/auth_providers.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  AppUser? _selected;
  String _pin = '';
  String? _error;
  int _attempts = 0;
  DateTime? _blockedUntil;
  Timer? _timer;
  bool _checking = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectUser(AppUser user) {
    setState(() {
      _selected = user;
      _pin = '';
      _error = null;
    });
  }

  void _back() {
    setState(() {
      _selected = null;
      _pin = '';
      _error = null;
    });
  }

  void _addDigit(String digit) {
    if (_checking || _isBlocked) return;
    if (_pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
  }

  void _deleteDigit() {
    if (_checking || _isBlocked || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  bool get _isBlocked =>
      _blockedUntil != null && DateTime.now().isBefore(_blockedUntil!);

  Future<void> _submit() async {
    final user = _selected;
    if (user == null || _pin.length < 4 || _checking) return;

    setState(() {
      _checking = true;
      _error = null;
    });

    final ok = await ref
        .read(authControllerProvider.notifier)
        .signIn(user.id, _pin);

    if (!mounted) return;
    if (ok) {
      ref.read(cartProvider.notifier).clear();
      return;
    }

    _attempts++;
    if (_attempts >= 5) {
      _blockedUntil = DateTime.now().add(const Duration(seconds: 30));
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 30), () {
        if (mounted) {
          setState(() {
            _attempts = 0;
            _blockedUntil = null;
          });
        }
      });
    }

    setState(() {
      _checking = false;
      _pin = '';
      _error = _isBlocked
          ? 'Demasiados intentos. Espera 30 segundos.'
          : 'PIN incorrecto';
    });
  }

  Future<void> _forgotPin() async {
    final user = _selected;
    if (user == null) return;
    if (!user.isAdmin) {
      setState(
        () => _error = 'Pide a un administrador que te cambie el PIN',
      );
      return;
    }

    final controller = TextEditingController();
    final newPin = TextEditingController();
    final confirm = TextEditingController();
    String? error;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Recuperar acceso'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Escribe el código de recuperación que guardaste al '
                    'activar los usuarios.',
                    variant: AppTextVariant.bodySmall,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Código de recuperación',
                    hint: 'ABCD-2345',
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Nuevo PIN',
                    controller: newPin,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Repetir PIN',
                    controller: confirm,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                  ),
                  if (error != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppText(
                      error!,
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
                onPressed: () async {
                  if (newPin.text != confirm.text) {
                    setDialogState(() => error = 'Los PIN no coinciden');
                    return;
                  }
                  try {
                    await ref
                        .read(authControllerProvider.notifier)
                        .resetPinWithRecovery(
                          adminId: user.id,
                          recoveryCode: controller.text,
                          newPin: newPin.text,
                        );
                    final ok = await ref
                        .read(authControllerProvider.notifier)
                        .signIn(user.id, newPin.text);
                    if (!context.mounted) return;
                    if (ok) {
                      ref.read(cartProvider.notifier).clear();
                      Navigator.pop(context);
                    }
                  } on AuthException catch (exception) {
                    setDialogState(() => error = exception.message);
                  } catch (exception) {
                    setDialogState(() => error = '$exception');
                  }
                },
                child: const Text('Restablecer'),
              ),
            ],
          );
        },
      ),
    );

    controller.dispose();
    newPin.dispose();
    confirm.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final users = auth.users.where((user) => user.active).toList();
    final selected = _selected ??
        (users.length == 1 ? users.first : null);

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'N',
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppText(
                    settings?.businessName ?? 'Novus',
                    variant: AppTextVariant.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  const AppText(
                    'Selecciona tu usuario para continuar',
                    variant: AppTextVariant.caption,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: selected == null
                        ? _buildUserPicker(users)
                        : _buildPinPad(selected),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const AppText(
                    'El carrito y la caja quedan asociados al usuario.',
                    variant: AppTextVariant.caption,
                    color: AppColors.textHint,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserPicker(List<AppUser> users) {
    if (users.isEmpty) {
      return const AppText(
        'No hay usuarios activos. Pide al administrador que cree uno.',
        color: AppColors.error,
      );
    }

    return Column(
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          alignment: WrapAlignment.center,
          children: [
            for (final user in users)
              InkWell(
                onTap: () => _selectUser(user),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 130,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 24,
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
                      const SizedBox(height: AppSpacing.sm),
                      AppText(
                        user.name,
                        variant: AppTextVariant.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      AppBadge(
                        UserRoles.label(user.role),
                        variant: user.isAdmin
                            ? AppBadgeVariant.primary
                            : AppBadgeVariant.outline,
                        size: AppBadgeSize.small,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPinPad(AppUser user) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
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
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppText(user.name, variant: AppTextVariant.titleMedium),
        const SizedBox(height: 2),
        AppText(
          'Ingresa tu PIN',
          variant: AppTextVariant.caption,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 6; i++)
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length
                      ? AppColors.primary
                      : AppColors.surfaceContainerHigh,
                  border: Border.all(color: AppColors.outlineVariant),
                ),
              ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppText(
            _error!,
            variant: AppTextVariant.caption,
            color: AppColors.error,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _Keypad(
          enabled: !_checking && !_isBlocked,
          onDigit: _addDigit,
          onDelete: _deleteDigit,
          onEnter: _pin.length >= 4 ? _submit : null,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          alignment: WrapAlignment.center,
          children: [
            if (ref.watch(authControllerProvider).users.length > 1)
              TextButton(
                onPressed: _back,
                child: const Text('Cambiar de usuario'),
              ),
            TextButton(
              onPressed: _forgotPin,
              child: const Text('Olvidé mi PIN'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.enabled,
    required this.onDigit,
    required this.onDelete,
    required this.onEnter,
  });

  final bool enabled;
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final VoidCallback? onEnter;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Column(
        children: [
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final digit in row)
                  _KeyButton(
                    label: digit,
                    onTap: enabled ? () => onDigit(digit) : null,
                  ),
              ],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _KeyButton(
                icon: Icons.backspace_outlined,
                onTap: enabled ? onDelete : null,
              ),
              _KeyButton(
                label: '0',
                onTap: enabled ? () => onDigit('0') : null,
              ),
              _KeyButton(
                icon: Icons.check,
                filled: true,
                onTap: enabled ? onEnter : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    this.label,
    this.icon,
    this.onTap,
    this.filled = false,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        width: 68,
        height: 60,
        child: Material(
          color: filled
              ? (enabled ? AppColors.primary : AppColors.surfaceContainerHigh)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Center(
              child: icon != null
                  ? Icon(
                      icon,
                      color: filled && enabled
                          ? AppColors.onPrimary
                          : (enabled
                                ? AppColors.textPrimary
                                : AppColors.textHint),
                    )
                  : Text(
                      label ?? '',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: enabled
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
