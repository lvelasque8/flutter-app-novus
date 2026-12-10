import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../../../shared/widgets/atoms/app_badge.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_card.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../../auth/models/app_permission.dart';
import '../../auth/providers/auth_providers.dart';
import '../../cash/providers/cash_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../sales/models/sale.dart';
import '../../sales/providers/sale_providers.dart';
import '../../settings/models/business_settings.dart';
import '../../settings/providers/settings_providers.dart';
import '../../sync/providers/remote_sync_providers.dart';
import '../data/whatsapp_statement.dart';
import '../models/account.dart';
import '../providers/account_providers.dart';
import '../widgets/customer_form_dialog.dart';

class AccountDetailPage extends ConsumerWidget {
  const AccountDetailPage({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerByIdProvider(customerId));
    final accountsAsync = ref.watch(customerAccountsProvider(customerId));
    final canManage = ref.watch(
      canProvider(AppPermissions.accountsManage),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(customerAsync.valueOrNull?.name ?? 'Cuenta'),
        centerTitle: false,
        actions: [
          if (customerAsync.valueOrNull != null && canManage)
            IconButton(
              tooltip: 'Editar cliente',
              onPressed: () async {
                final updated = await showCustomerFormDialog(
                  context,
                  customer: customerAsync.valueOrNull,
                );
                if (updated != null) {
                  ref.invalidate(customerByIdProvider(customerId));
                  ref.invalidate(customersProvider);
                }
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: accountsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text('No se pudo cargar la cuenta: $error'),
            ),
            data: (accounts) {
              final customer = customerAsync.valueOrNull;
              final total =
                  accounts.fold<double>(0, (sum, account) => sum + account.total);
              final paid =
                  accounts.fold<double>(0, (sum, account) => sum + account.paid);
              final balance = (total - paid).clamp(0, double.infinity);

              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.primaryContainer,
                              child: Text(
                                customer?.name.isNotEmpty == true
                                    ? customer!.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 20,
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
                                    customer?.name ?? 'Cliente',
                                    variant: AppTextVariant.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  AppText(
                                    [
                                      if (customer?.document.isNotEmpty ==
                                          true)
                                        customer!.document,
                                      if (customer?.phone.isNotEmpty == true)
                                        customer!.phone,
                                    ].join(' · '),
                                    variant: AppTextVariant.bodySmall,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                            AppBadge(
                              balance > 0
                                  ? 'Debe ${Money.usd(balance)}'
                                  : 'Al día',
                              variant: balance > 0
                                  ? AppBadgeVariant.warning
                                  : AppBadgeVariant.success,
                            ),
                          ],
                        ),
                        const Divider(height: AppSpacing.xl2),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: 'Total fiado',
                                value: Money.usd(total),
                              ),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: 'Abonado',
                                value: Money.usd(paid),
                              ),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: 'Saldo',
                                value: Money.usd(balance),
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                        if (customer != null && customer.hasCreditLimit) ...[
                          const SizedBox(height: AppSpacing.md),
                          AppText(
                            balance > customer.creditLimit
                                ? 'Límite de crédito: '
                                    '${Money.usd(customer.creditLimit)} · '
                                    'Excedido'
                                : 'Límite de crédito: '
                                    '${Money.usd(customer.creditLimit)}',
                            variant: AppTextVariant.bodySmall,
                            color: balance > customer.creditLimit
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (accounts.isEmpty)
                    const AppCard(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: AppText(
                          'Este cliente no tiene cuentas por cobrar.',
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...accounts.map(
                      (account) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _AccountCard(
                          account: account,
                          customerId: customerId,
                          customer: customer,
                        ),
                      ),
                    ),
                  if (customer != null && canManage) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        AppButton(
                          'Enviar cuenta por WhatsApp',
                          variant: AppButtonVariant.secondary,
                          icon: Icons.chat_outlined,
                          onPressed: () => _sendWhatsApp(
                            context,
                            ref,
                            customer,
                            accounts,
                          ),
                        ),
                        AppButton(
                          'Enviar recordatorio',
                          variant: AppButtonVariant.secondary,
                          icon: Icons.notifications_active_outlined,
                          onPressed: () => _sendReminder(
                            context,
                            ref,
                            customer,
                            accounts,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

Future<void> _sendWhatsApp(
  BuildContext context,
  WidgetRef ref,
  Customer customer,
  List<Account> accounts,
) async {
  if (customer.phone.trim().isEmpty) {
    _showSnack(
      context,
      'Agrega el teléfono del cliente para enviar por WhatsApp',
    );
    return;
  }
  if (accounts.isEmpty) {
    _showSnack(context, 'Este cliente no tiene cuentas pendientes');
    return;
  }

  final settings =
      ref.read(settingsProvider).valueOrNull ?? BusinessSettings.initial();
  final message = WhatsAppStatement.buildMessage(
    settings: settings,
    customer: customer,
    accounts: accounts,
  );

  final opened = await WhatsAppStatement.open(
    phone: customer.phone,
    message: message,
  );

  if (!opened && context.mounted) {
    _showSnack(
      context,
      'No se pudo abrir WhatsApp. Verifica que esté instalado.',
    );
  }
}

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

Future<void> _sendReminder(
  BuildContext context,
  WidgetRef ref,
  Customer customer,
  List<Account> accounts,
) async {
  if (customer.phone.trim().isEmpty) {
    _showSnack(
      context,
      'Agrega el teléfono del cliente para enviar el recordatorio',
    );
    return;
  }
  final open =
      accounts.where((account) => !account.isPaid && account.balance > 0.005)
          .toList();
  if (open.isEmpty) {
    _showSnack(context, 'Este cliente no tiene saldo pendiente');
    return;
  }

  final settings =
      ref.read(settingsProvider).valueOrNull ?? BusinessSettings.initial();
  final message = WhatsAppStatement.buildReminder(
    settings: settings,
    customer: customer,
    accounts: open,
  );

  final opened = await WhatsAppStatement.open(
    phone: customer.phone,
    message: message,
  );
  if (!opened) {
    if (context.mounted) {
      _showSnack(
        context,
        'No se pudo abrir WhatsApp. Verifica que esté instalado.',
      );
    }
    return;
  }

  final repository = ref.read(accountRepositoryProvider);
  for (final account in open) {
    await repository.markReminder(account.id);
  }
  ref.invalidate(customerAccountsProvider(customer.id));
  ref.invalidate(collectionProvider);
  ref.invalidate(dashboardProvider);
  if (context.mounted) {
    _showSnack(context, 'Recordatorio preparado para ${customer.name}');
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          variant: AppTextVariant.caption,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: 2),
        AppText(
          value,
          variant: AppTextVariant.titleMedium,
          color: color,
        ),
      ],
    );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard({
    required this.account,
    required this.customerId,
    required this.customer,
  });

  final Account account;
  final String customerId;
  final Customer? customer;

  String? get _dueText {
    final due = account.dueDate;
    if (due == null) return null;
    if (account.isOverdue) {
      final days = account.overdueDays;
      return 'Vencida hace $days ${days == 1 ? 'día' : 'días'}';
    }
    final now = DateTime.now();
    final days = DateTime(due.year, due.month, due.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (days == 0) return 'Vence hoy';
    return 'Vence el ${Money.date(due)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(accountPaymentsProvider(account.id));
    final canManage = ref.watch(
      canProvider(AppPermissions.accountsManage),
    );
    final dueText = _dueText;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'Cuenta del ${Money.date(account.createdAt)}',
                      variant: AppTextVariant.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      'Total ${Money.usd(account.total)} · '
                      'Abonado ${Money.usd(account.paid)}',
                      variant: AppTextVariant.caption,
                      color: AppColors.textSecondary,
                    ),
                    if (dueText != null) ...[
                      const SizedBox(height: 2),
                      AppText(
                        dueText,
                        variant: AppTextVariant.caption,
                        color: account.isOverdue
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ],
                  ],
                ),
              ),
              AppBadge(
                account.isPaid
                    ? 'Pagada'
                    : account.isOverdue
                        ? 'Vencida'
                        : 'Saldo ${Money.usd(account.balance)}',
                variant: account.isPaid
                    ? AppBadgeVariant.success
                    : account.isOverdue
                        ? AppBadgeVariant.error
                        : AppBadgeVariant.warning,
                size: AppBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (canManage && !account.isPaid)
                AppButton(
                  'Abonar',
                  icon: Icons.add_card,
                  size: AppButtonSize.small,
                  onPressed: () => _showAbono(context, ref),
                ),
              if (canManage && !account.isPaid)
                AppButton(
                  'Saldar cuenta',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.check_circle_outline,
                  size: AppButtonSize.small,
                  onPressed: () => _showAbono(context, ref, full: true),
                ),
              if (canManage)
                TextButton.icon(
                  onPressed: () => _changeDueDate(context, ref),
                  icon: const Icon(Icons.event_outlined, size: 18),
                  label: Text(
                    account.dueDate == null
                        ? 'Poner vencimiento'
                        : 'Vencimiento',
                  ),
                ),
              if (canManage && account.dueDate != null)
                TextButton(
                  onPressed: () => _clearDueDate(ref),
                  child: const Text('Quitar'),
                ),
              TextButton(
                onPressed: () => _showPayments(context, payments.valueOrNull),
                child: const Text('Ver abonos'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _changeDueDate(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: account.dueDate ?? now.add(const Duration(days: 15)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      helpText: 'Vencimiento de la cuenta',
      cancelText: 'Cancelar',
      confirmText: 'Guardar',
    );
    if (picked == null) return;

    await ref
        .read(accountRepositoryProvider)
        .updateDueDate(account.id, picked);
    _refresh(ref);
  }

  Future<void> _clearDueDate(WidgetRef ref) async {
    await ref.read(accountRepositoryProvider).updateDueDate(account.id, null);
    _refresh(ref);
  }

  void _refresh(WidgetRef ref) {
    ref.invalidate(customerAccountsProvider(customerId));
    ref.invalidate(accountsProvider);
    ref.invalidate(collectionProvider);
    ref.invalidate(dashboardProvider);
    ref.read(remoteSyncControllerProvider.notifier).requestSync();
  }

  Future<void> _showAbono(
    BuildContext context,
    WidgetRef ref, {
    bool full = false,
  }) async {
    final data = await showDialog<_AbonoData>(
      context: context,
      builder: (context) => _AbonoDialog(
        balance: account.balance,
        initialAmount: full ? account.balance : null,
      ),
    );
    if (data == null) return;

    try {
      await ref.read(accountRepositoryProvider).addPayment(
            accountId: account.id,
            amount: data.amount,
            method: data.method,
            note: data.note,
          );
      ref.invalidate(accountsProvider);
      ref.invalidate(customerAccountsProvider(customerId));
      ref.invalidate(accountPaymentsProvider(account.id));
      ref.invalidate(collectionProvider);
      ref.invalidate(receivableTotalProvider);
      ref.invalidate(openAccountsCountProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(salesProvider);
      ref.invalidate(todayTotalProvider);
      ref.invalidate(todayCountProvider);
      ref.invalidate(cashSummaryProvider);
      ref.read(remoteSyncControllerProvider.notifier).requestSync();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Abono registrado')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo registrar: $error')),
        );
      }
    }
  }

  void _showPayments(BuildContext context, List<AccountPayment>? payments) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abonos registrados'),
        content: SizedBox(
          width: 460,
          child: payments == null || payments.isEmpty
              ? const Text('Todavía no hay abonos.')
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: payments.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final payment = payments[index];
                    return ListTile(
                      dense: true,
                      title: Text(Money.usd(payment.amount)),
                      subtitle: Text(
                        '${Money.dateTime(payment.createdAt)} · '
                        '${payment.method}',
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _AbonoData {
  const _AbonoData({
    required this.amount,
    required this.method,
    required this.note,
  });

  final double amount;
  final String method;
  final String note;
}

class _AbonoDialog extends StatefulWidget {
  const _AbonoDialog({required this.balance, this.initialAmount});

  final double balance;
  final double? initialAmount;

  @override
  State<_AbonoDialog> createState() => _AbonoDialogState();
}

class _AbonoDialogState extends State<_AbonoDialog> {
  late final TextEditingController _amount;
  final _note = TextEditingController();
  String _method = 'efectivo_bs';

  bool get _isFull {
    final initial = widget.initialAmount;
    return initial != null && (initial - widget.balance).abs() <= 0.005;
  }

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.initialAmount != null
          ? widget.initialAmount!.toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final amount = Money.parse(_amount.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un monto válido')),
      );
      return;
    }
    if (amount > widget.balance + 0.005) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'El abono no puede superar el saldo de ${Money.usd(widget.balance)}',
          ),
        ),
      );
      return;
    }
    Navigator.pop(
      context,
      _AbonoData(
        amount: amount,
        method: _method,
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(_isFull ? 'Saldar cuenta' : 'Registrar abono'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Saldo pendiente: ${Money.usd(widget.balance)}',
              variant: AppTextVariant.bodyMedium,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _amount.text = widget.balance.toStringAsFixed(2);
                  });
                },
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('Pagar saldo completo'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: 'Monto (USD)',
              hint: '0,00',
              controller: _amount,
              autofocus: widget.initialAmount == null,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: AppSpacing.md),
            const AppText(
              'Forma de pago',
              variant: AppTextVariant.labelMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                PaymentMethods.efectivoBs,
                PaymentMethods.efectivoUsd,
                PaymentMethods.pagoMovil,
                PaymentMethods.transferencia,
              ].map((method) {
                final selected = _method == method;
                return ChoiceChip(
                  label: Text(PaymentMethods.label(method)),
                  selected: selected,
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _method = method),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nota (opcional)',
              controller: _note,
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        AppButton('Guardar abono', onPressed: _confirm),
      ],
    );
  }
}
