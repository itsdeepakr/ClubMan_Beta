import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/liquor_models.dart';
import '../providers/liquor_provider.dart';

/// KMS New Order screen – member places an order from the available menu.
class KmsOrderScreen extends ConsumerStatefulWidget {
  const KmsOrderScreen({super.key});

  @override
  ConsumerState<KmsOrderScreen> createState() => _KmsOrderScreenState();
}

class _KmsOrderScreenState extends ConsumerState<KmsOrderScreen> {
  final _memberNameCtrl = TextEditingController();
  final _memberIdCtrl = TextEditingController();
  final _tableCtrl = TextEditingController();
  final Map<String, int> _cart = {}; // itemId → quantity
  bool _loading = false;

  @override
  void dispose() {
    _memberNameCtrl.dispose();
    _memberIdCtrl.dispose();
    _tableCtrl.dispose();
    super.dispose();
  }

  double _total(List<LiquorItemModel> items) {
    double t = 0;
    for (final entry in _cart.entries) {
      final item = items.firstWhere((i) => i.id == entry.key,
          orElse: () => throw Exception('Item not found'));
      t += item.clubPrice * entry.value;
    }
    return t;
  }

  Future<void> _placeOrder(List<LiquorItemModel> allItems) async {
    if (_memberNameCtrl.text.isEmpty || _tableCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Fill member name and table/room')));
      return;
    }
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least one item')));
      return;
    }
    setState(() => _loading = true);
    try {
      final orderItems = _cart.entries.map((e) {
        final item = allItems.firstWhere((i) => i.id == e.key);
        return LiquorOrderItem(
          itemId: item.id,
          itemName: item.name,
          quantity: e.value,
          unitPrice: item.clubPrice,
          mrp: item.mrpPrice,
        );
      }).toList();

      final order = LiquorOrderModel(
        id: '',
        memberId: _memberIdCtrl.text.trim(),
        memberName: _memberNameCtrl.text.trim(),
        tableOrRoom: _tableCtrl.text.trim(),
        items: orderItems,
        totalAmount: _total(allItems),
        status: 'Pending',
        createdAt: DateTime.now(),
      );
      await ref.read(liquorRepositoryProvider).placeOrder(order);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Order placed – sent to KMS'),
          backgroundColor: AppColors.success,
        ));
        context.go('/liquor');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'),
                backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(liquorItemsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/liquor')),
        title: const Text('New Bar Order'),
      ),
      body: itemsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryRed)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          final available = items.where((i) => i.isAvailable && i.currentStock > 0).toList();
          final total = _total(available.isEmpty ? [] : items);

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Member & Table
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(children: [
                          TextField(
                            controller: _memberNameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Member Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _memberIdCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Member ID (optional)',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _tableCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Table / Room Number *',
                              prefixIcon: Icon(Icons.table_restaurant_outlined),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      const SectionHeader(title: 'Select Items'),
                      const SizedBox(height: 10),
                      if (available.isEmpty)
                        const EmptyStateView(
                          icon: Icons.liquor_outlined,
                          title: 'No items in stock',
                        )
                      else
                        ...available.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _MenuItemRow(
                                item: item,
                                qty: _cart[item.id] ?? 0,
                                onQtyChanged: (q) {
                                  setState(() {
                                    if (q == 0) {
                                      _cart.remove(item.id);
                                    } else {
                                      _cart[item.id] = q;
                                    }
                                  });
                                },
                              ),
                            )),
                    ],
                  ),
                ),
              ),
              // ── Order Summary Footer ────────────────────────────────────
              if (_cart.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.cardSurface,
                    border: Border(
                        top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${_cart.values.fold(0, (a, b) => a + b)} items',
                                style: AppTextStyles.bodySmall),
                            Text(formatCurrency(total),
                                style: AppTextStyles.kpiMedium
                                    .copyWith(color: AppColors.primaryRed)),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed:
                            _loading ? null : () => _placeOrder(items),
                        icon: const Icon(Icons.send_outlined),
                        label: const Text('Place Order'),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  final LiquorItemModel item;
  final int qty;
  final ValueChanged<int> onQtyChanged;

  const _MenuItemRow({
    required this.item,
    required this.qty,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: qty > 0 ? AppColors.primaryRedLight : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: qty > 0 ? AppColors.primaryRed.withOpacity(0.3) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTextStyles.labelLarge),
                Text('${item.brand} · Stock: ${item.currentStock}',
                    style: AppTextStyles.bodySmall),
                Text(formatCurrency(item.clubPrice),
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.primaryRed)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: qty > 0 ? () => onQtyChanged(qty - 1) : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: AppColors.primaryRed,
              ),
              SizedBox(
                width: 32,
                child: Text(qty.toString(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineSmall),
              ),
              IconButton(
                onPressed: qty < item.currentStock
                    ? () => onQtyChanged(qty + 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
                color: AppColors.primaryRed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
