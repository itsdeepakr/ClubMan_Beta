import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/liquor_models.dart';
import '../providers/liquor_provider.dart';

/// KMS Fulfilment View – kitchen-facing screen showing all live orders.
class KmsFulfilmentScreen extends ConsumerWidget {
  const KmsFulfilmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync =
        ref.watch(ordersByStatusProvider('Pending'));
    final preparingAsync =
        ref.watch(ordersByStatusProvider('Preparing'));

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/liquor')),
        title: const Text('KMS – Fulfilment View'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, color: AppColors.success, size: 8),
                const SizedBox(width: 6),
                Text('Live', style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.success)),
              ],
            ),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Pending Column ───────────────────────────────────────────────
          Expanded(
            child: _KmsColumn(
              title: 'Pending Orders',
              titleColor: AppColors.warning,
              asyncOrders: pendingAsync,
              actionLabel: 'Start Preparing',
              actionStatus: 'Preparing',
              actionColor: AppColors.primaryRed,
            ),
          ),
          Container(width: 1, color: AppColors.border),
          // ── Preparing Column ──────────────────────────────────────────────
          Expanded(
            child: _KmsColumn(
              title: 'Preparing',
              titleColor: AppColors.primaryRed,
              asyncOrders: preparingAsync,
              actionLabel: 'Dispatch ✓',
              actionStatus: 'Dispatched',
              actionColor: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

class _KmsColumn extends ConsumerWidget {
  final String title;
  final Color titleColor;
  final AsyncValue<List<LiquorOrderModel>> asyncOrders;
  final String actionLabel;
  final String actionStatus;
  final Color actionColor;

  const _KmsColumn({
    required this.title,
    required this.titleColor,
    required this.asyncOrders,
    required this.actionLabel,
    required this.actionStatus,
    required this.actionColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          color: titleColor.withOpacity(0.08),
          child: Row(
            children: [
              Icon(Icons.local_bar_outlined, color: titleColor, size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: AppTextStyles.headlineSmall
                      .copyWith(color: titleColor)),
              const Spacer(),
              asyncOrders.when(
                data: (o) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: titleColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${o.length}',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.cardSurface)),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        Expanded(
          child: asyncOrders.when(
            loading: () => const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primaryRed)),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (orders) {
              if (orders.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.check_circle_outline,
                  title: 'Queue clear',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _KmsOrderTicket(
                  order: orders[i],
                  actionLabel: actionLabel,
                  actionStatus: actionStatus,
                  actionColor: actionColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _KmsOrderTicket extends ConsumerWidget {
  final LiquorOrderModel order;
  final String actionLabel;
  final String actionStatus;
  final Color actionColor;

  const _KmsOrderTicket({
    required this.order,
    required this.actionLabel,
    required this.actionStatus,
    required this.actionColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.border.withOpacity(0.5),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.memberName,
                        style: AppTextStyles.labelLarge),
                    Text(
                        'Table: ${order.tableOrRoom} · ${DateFormat('HH:mm').format(order.createdAt)}',
                        style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              Text(formatCurrency(order.totalAmount),
                  style: AppTextStyles.kpiMedium
                      .copyWith(color: AppColors.primaryRed)),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 6),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                      child: Text(item.itemName,
                          style: AppTextStyles.bodyMedium)),
                  Text('×${item.quantity}',
                      style: AppTextStyles.headlineSmall
                          .copyWith(color: AppColors.primaryRed)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: actionColor,
                minimumSize: const Size(double.infinity, 40),
              ),
              onPressed: () => ref
                  .read(liquorRepositoryProvider)
                  .updateOrderStatus(order.id, actionStatus),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
