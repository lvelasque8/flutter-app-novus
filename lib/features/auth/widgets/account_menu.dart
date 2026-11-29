import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../cash/data/cash_repository.dart';
import '../../sales/providers/cart_provider.dart';
import '../models/app_user.dart';
import '../providers/auth_providers.dart';

class AccountMenu extends ConsumerWidget {
  const AccountMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    if (!auth.enabled || user == null) {
      return const SizedBox.shrink();
    }

    return PopupMenuButton<String>(
      tooltip: 'Usuario',
      onSelected: (value) async {
        if (value == 'lock') {
          await _lock(context, ref);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                UserRoles.label(user.role),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'lock',
          child: Row(
            children: [
              Icon(Icons.lock_outline, size: 20),
              SizedBox(width: 10),
              Text('Cambiar de usuario'),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: CircleAvatar(
          radius: 17,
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
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _lock(BuildContext context, WidgetRef ref) async {
    final openSession = await CashRepository().getOpenSession();
    if (openSession != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Cierra la caja antes de cambiar de usuario. '
              'Así cada turno queda con su responsable.',
            ),
          ),
        );
      }
      return;
    }

    ref.read(cartProvider.notifier).clear();
    ref.read(authControllerProvider.notifier).lock();
  }
}
