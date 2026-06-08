import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/subscription_model.dart';
import '../providers/subscription_provider.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  String _filter = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final subAsync = ref.watch(subscriptionsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(title: const Text('Fees & Subscriptions')),
      body: subAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryRed)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (subs) {
          // ── KPI aggregation ─────────────────────────────────────────────
          final total = subs.length;
          final paid = subs.where((s) => s.status == 'Paid').length;
          final pending = subs.where((s) => s.status == 'Pending').length;
          final overdueList =
              subs.where((s) => s.isOverdue).toList();
          final totalOutstanding = subs.fold<double>(
              0.0, (sum, s) => sum + s.outstandingBalance);

          // ── Filter ──────────────────────────────────────────────────────
          final filtered = subs.where((s) {
            final matchFilter = _filter == 'All' ||
                (_filter == 'Paid' && s.status == 'Paid') ||
                (_filter == 'Pending' && s.status == 'Pending') ||
                (_filter == 'Overdue' && s.isOverdue);
            final matchSearch = _search.isEmpty ||
                s.memberName.toLowerCase().contains(_search) ||
                s.memberId.toLowerCase().contains(_search);
            return matchFilter && matchSearch;
          }).toList();

          return Column(
            children: [
              // ── KPI Row ──────────────────────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    _kpiChip('Total', total.toString(), AppColors.textSecondary),
                    const SizedBox(width: 10),
                    _kpiChip('Paid', paid.toString(), AppColors.success),
                    const SizedBox(width: 10),
                    _kpiChip('Pending', pending.toString(), AppColors.warning),
                    const SizedBox(width: 10),
                    _kpiChip('Overdue', overdueList.length.toString(),
                        AppColors.error),
                    const SizedBox(width: 10),
                    _kpiChip('Outstanding',
                        formatCurrency(totalOutstanding), AppColors.error),
                  ],
                ),
              ),

              // ── Dues Banner ───────────────────────────────────────────────
              if (overdueList.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.error.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${overdueList.length} overdue account(s) — Total outstanding: ${formatCurrency(totalOutstanding)}',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Search ────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v.toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Search member name or ID…',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),

              // ── Filter Chips ─────────────────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: ['All', 'Paid', 'Pending', 'Overdue']
                      .map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(f),
                            selected: _filter == f,
                            onSelected: (_) =>
                                setState(() => _filter = f),
                            selectedColor: AppColors.primaryRedLight,
                            checkmarkColor: AppColors.primaryRed,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              // ── List ──────────────────────────────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'No records found',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, i) =>
                            _SubscriptionCard(sub: filtered[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kpiChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(value,
              style: AppTextStyles.kpiMedium.copyWith(color: color)),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  final SubscriptionModel sub;
  const _SubscriptionCard({required this.sub});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overdue = sub.isOverdue;
    final effectiveStatus = overdue ? 'Overdue' : sub.status;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: overdue ? AppColors.errorLight : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: overdue
              ? AppColors.error.withOpacity(0.4)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryRedLight,
            child: Text(
              sub.memberName.isNotEmpty
                  ? sub.memberName[0].toUpperCase()
                  : '?',
              style: AppTextStyles.headlineSmall
                  .copyWith(color: AppColors.primaryRed),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sub.memberName, style: AppTextStyles.labelLarge),
                Text(sub.memberId,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
                if (overdue)
                  Text(
                    'Due: ${DateFormat('d MMM yyyy').format(sub.dueDate)} · Outstanding: ${formatCurrency(sub.outstandingBalance)}',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.error),
                  )
                else
                  Text(
                    'Due: ${DateFormat('d MMM yyyy').format(sub.dueDate)}',
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(effectiveStatus),
              const SizedBox(height: 6),
              Text(formatCurrency(sub.amount),
                  style: AppTextStyles.kpiMedium.copyWith(
                      color: overdue
                          ? AppColors.error
                          : AppColors.textPrimary)),
            ],
          ),
          if (sub.status != AppConstants.statusPaid) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.check_circle_outline,
                  color: AppColors.success),
              tooltip: 'Mark as Paid',
              onPressed: () async {
                final confirm = await showConfirmDialog(
                  context,
                  title: 'Confirm Payment',
                  message:
                      'Mark ${sub.memberName}\'s subscription as Paid?',
                  confirmLabel: 'Mark Paid',
                );
                if (confirm == true && context.mounted) {
                  await ref
                      .read(subscriptionRepositoryProvider)
                      .markAsPaid(sub.id, sub.memberName);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
