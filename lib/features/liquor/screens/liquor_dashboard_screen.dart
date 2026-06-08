import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/liquor_models.dart';
import '../providers/liquor_provider.dart';

class LiquorDashboardScreen extends ConsumerStatefulWidget {
  const LiquorDashboardScreen({super.key});

  @override
  ConsumerState<LiquorDashboardScreen> createState() =>
      _LiquorDashboardScreenState();
}

class _LiquorDashboardScreenState
    extends ConsumerState<LiquorDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(liquorItemsStreamProvider);
    final ordersAsync = ref.watch(activeOrdersStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        title: const Text('Bar & Liquor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Add Item',
            onPressed: () => context.go('/liquor/item/new'),
          ),
          IconButton(
            icon: const Icon(Icons.kitchen_outlined),
            tooltip: 'KMS Fulfilment View',
            onPressed: () => context.go('/liquor/fulfilment'),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Inventory'),
            Tab(text: 'Active Orders'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // ── Inventory Tab ─────────────────────────────────────────────────
          itemsAsync.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryRed)),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (items) => _InventoryView(items: items),
          ),
          // ── Active Orders Tab ─────────────────────────────────────────────
          ordersAsync.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryRed)),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (orders) => _ActiveOrdersView(orders: orders),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/liquor/order/new'),
        icon: const Icon(Icons.add_shopping_cart_outlined),
        label: const Text('New Order'),
      ),
    );
  }
}

// ── Inventory View ─────────────────────────────────────────────────────────────
class _InventoryView extends StatefulWidget {
  final List<LiquorItemModel> items;
  const _InventoryView({required this.items});

  @override
  State<_InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<_InventoryView> {
  String _search = '';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = <String>{'All'};
    for (final i in widget.items) {
      categories.add(i.category);
    }

    final filtered = widget.items.where((i) {
      final matchSearch = _search.isEmpty ||
          i.name.toLowerCase().contains(_search) ||
          i.brand.toLowerCase().contains(_search);
      final matchCat = _category == 'All' || i.category == _category;
      return matchSearch && matchCat;
    }).toList();

    // KPI summary
    final totalItems = widget.items.length;
    final lowStock =
        widget.items.where((i) => i.currentStock <= 5 && i.currentStock > 0).length;
    final outOfStock = widget.items.where((i) => i.currentStock == 0).length;

    return Column(
      children: [
        // KPI row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              KpiCard(
                  title: 'Total Items',
                  value: totalItems.toString(),
                  icon: Icons.liquor_outlined),
              const SizedBox(width: 10),
              KpiCard(
                  title: 'Low Stock',
                  value: lowStock.toString(),
                  icon: Icons.warning_amber_outlined,
                  iconColor: AppColors.warning,
                  valueColor: AppColors.warning),
              const SizedBox(width: 10),
              KpiCard(
                  title: 'Out of Stock',
                  value: outOfStock.toString(),
                  icon: Icons.remove_shopping_cart_outlined,
                  iconColor: AppColors.error,
                  valueColor: AppColors.error),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
            decoration: const InputDecoration(
              hintText: 'Search items…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            children: categories
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                      selectedColor: AppColors.primaryRedLight,
                      checkmarkColor: AppColors.primaryRed,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyStateView(
                  icon: Icons.liquor_outlined,
                  title: 'No items found',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) =>
                      _LiquorItemCard(item: filtered[i]),
                ),
        ),
      ],
    );
  }
}

class _LiquorItemCard extends ConsumerWidget {
  final LiquorItemModel item;
  const _LiquorItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockColor = item.currentStock == 0
        ? AppColors.error
        : item.currentStock <= 5
            ? AppColors.warning
            : AppColors.success;

    return InkWell(
      onTap: () => context.go('/liquor/item/${item.id}/edit'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.highlightBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.liquor_outlined,
                  color: AppColors.primaryRed, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppTextStyles.labelLarge),
                  Text('${item.brand} · ${item.category}',
                      style: AppTextStyles.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('MRP: ${formatCurrency(item.mrpPrice)}',
                          style: AppTextStyles.bodySmall.copyWith(
                              decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 8),
                      Text('Club: ${formatCurrency(item.clubPrice)}',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.primaryRed)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: stockColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: stockColor.withOpacity(0.4)),
                  ),
                  child: Text('${item.currentStock} ${item.unit}s',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: stockColor)),
                ),
                const SizedBox(height: 6),
                Text(
                  '−${item.discountPercent.toStringAsFixed(0)}%',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.success),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Active Orders View ─────────────────────────────────────────────────────────
class _ActiveOrdersView extends ConsumerWidget {
  final List<LiquorOrderModel> orders;
  const _ActiveOrdersView({required this.orders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return const EmptyStateView(
        icon: Icons.kitchen_outlined,
        title: 'No active orders',
        subtitle: 'Place a new order to see it here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _OrderCard(order: orders[i]),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final LiquorOrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: order.status == 'Preparing'
              ? AppColors.warning.withOpacity(0.5)
              : AppColors.border,
        ),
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
                    Text(order.memberName, style: AppTextStyles.labelLarge),
                    Text('Table/Room: ${order.tableOrRoom}',
                        style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              StatusBadge(order.status),
              const SizedBox(width: 8),
              Text(formatCurrency(order.totalAmount),
                  style: AppTextStyles.kpiMedium),
            ],
          ),
          const SizedBox(height: 10),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.fiber_manual_record,
                      size: 8, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item.itemName,
                      style: AppTextStyles.bodySmall)),
                  Text('×${item.quantity}',
                      style: AppTextStyles.bodySmall),
                  const SizedBox(width: 12),
                  Text(formatCurrency(item.lineTotal),
                      style: AppTextStyles.labelMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (order.status == 'Pending')
                ElevatedButton.icon(
                  onPressed: () => ref
                      .read(liquorRepositoryProvider)
                      .updateOrderStatus(order.id, 'Preparing'),
                  icon: const Icon(Icons.kitchen_outlined, size: 16),
                  label: const Text('Start Preparing'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                  ),
                ),
              if (order.status == 'Preparing')
                ElevatedButton.icon(
                  onPressed: () => ref
                      .read(liquorRepositoryProvider)
                      .updateOrderStatus(order.id, 'Dispatched'),
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text('Mark Dispatched'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    minimumSize: const Size(0, 36),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
