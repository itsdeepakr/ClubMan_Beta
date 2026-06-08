import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../guests/providers/guest_provider.dart';
import '../../liquor/providers/liquor_provider.dart';
import '../../subscriptions/providers/subscription_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subsAsync = ref.watch(subscriptionsStreamProvider);
    final guestsAsync = ref.watch(todayGuestEntriesProvider);
    final ordersAsync = ref.watch(ordersByStatusProvider('Dispatched'));

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(title: const Text('Executive Reports')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Date Header ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryRed,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      color: AppColors.cardSurface, size: 20),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                        style: AppTextStyles.headlineMedium
                            .copyWith(color: AppColors.cardSurface),
                      ),
                      Text('Daily Operations Report',
                          style: AppTextStyles.bodySmall.copyWith(
                              color:
                                  AppColors.cardSurface.withOpacity(0.8))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── KPI Cards ─────────────────────────────────────────────────
            const SectionHeader(title: "Today's Financial Summary"),
            const SizedBox(height: 12),

            subsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => const SizedBox.shrink(),
              data: (subs) {
                final subRevenue = subs
                    .where((s) {
                      if (s.paidAt == null) return false;
                      return isSameDay(s.paidAt!, DateTime.now());
                    })
                    .fold<double>(0, (sum, s) => sum + s.amount);

                return Column(
                  children: [
                    Row(children: [
                      Expanded(
                        child: KpiCard(
                          title: 'Subscription Revenue',
                          value: formatCurrency(subRevenue),
                          icon: Icons.receipt_long_outlined,
                          iconColor: AppColors.success,
                          valueColor: AppColors.success,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),

                    // Bar Revenue from dispatched orders today
                    ordersAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (orders) {
                        final todayOrders = orders.where((o) {
                          final f = o.fulfilledAt;
                          return f != null && isSameDay(f, DateTime.now());
                        }).toList();
                        final barRevenue = todayOrders.fold<double>(
                            0, (s, o) => s + o.totalAmount);
                        final barOrders = todayOrders.length;

                        return guestsAsync.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                          data: (guests) {
                            final guestRevenue = guests.fold<double>(
                                0, (s, g) => s + g.entryFee);
                            final totalRevenue = subRevenue +
                                barRevenue +
                                guestRevenue;

                            return Column(children: [
                              Row(children: [
                                Expanded(
                                  child: KpiCard(
                                    title: 'Bar Revenue',
                                    value: formatCurrency(barRevenue),
                                    icon: Icons.local_bar_outlined,
                                    iconColor: AppColors.primaryRed,
                                    valueColor: AppColors.primaryRed,
                                    subtitle:
                                        '$barOrders orders dispatched',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: KpiCard(
                                    title: 'Guest Entry Fees',
                                    value: formatCurrency(guestRevenue),
                                    icon: Icons.people_outline,
                                    iconColor: AppColors.warning,
                                    valueColor: AppColors.warning,
                                    subtitle:
                                        '${guests.length} guests today',
                                  ),
                                ),
                              ]),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.highlightBackground,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.account_balance_outlined,
                                        color: AppColors.primaryRed,
                                        size: 28),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Total Daily Revenue',
                                              style:
                                                  AppTextStyles.bodySmall),
                                          Text(
                                            formatCurrency(totalRevenue),
                                            style: AppTextStyles.kpiLarge
                                                .copyWith(
                                                    color:
                                                        AppColors.primaryRed),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              // ── Revenue Pie Chart ─────────────────────
                              if (totalRevenue > 0)
                                _RevenuePieChart(
                                  subRevenue: subRevenue,
                                  barRevenue: barRevenue,
                                  guestRevenue: guestRevenue,
                                ),
                              const SizedBox(height: 20),

                              // ── WhatsApp Dispatch Button ──────────────
                              _WhatsAppDispatchButton(
                                summary: _buildSummaryText(
                                  subRevenue: subRevenue,
                                  barRevenue: barRevenue,
                                  guestRevenue: guestRevenue,
                                  totalRevenue: totalRevenue,
                                  guestCount: guests.length,
                                  orderCount: barOrders,
                                ),
                              ),
                            ]);
                          },
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _buildSummaryText({
    required double subRevenue,
    required double barRevenue,
    required double guestRevenue,
    required double totalRevenue,
    required int guestCount,
    required int orderCount,
  }) {
    final date = DateFormat('d MMM yyyy').format(DateTime.now());
    return '''🏛️ *CLUBMAN – Daily Report*
📅 $date

📊 *Revenue Summary*
• Subscription Fees: ${formatCurrency(subRevenue)}
• Bar Revenue: ${formatCurrency(barRevenue)} ($orderCount orders)
• Guest Entry Fees: ${formatCurrency(guestRevenue)} ($guestCount guests)
━━━━━━━━━━━━━━━
💰 *Total Revenue: ${formatCurrency(totalRevenue)}*

_Generated by Clubman App_''';
  }
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// ── Revenue Pie Chart ──────────────────────────────────────────────────────────
class _RevenuePieChart extends StatelessWidget {
  final double subRevenue;
  final double barRevenue;
  final double guestRevenue;

  const _RevenuePieChart({
    required this.subRevenue,
    required this.barRevenue,
    required this.guestRevenue,
  });

  @override
  Widget build(BuildContext context) {
    final total = subRevenue + barRevenue + guestRevenue;
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Revenue Breakdown'),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  if (subRevenue > 0)
                    PieChartSectionData(
                      value: subRevenue,
                      title:
                          '${(subRevenue / total * 100).toStringAsFixed(0)}%',
                      color: AppColors.success,
                      radius: 60,
                      titleStyle: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.cardSurface),
                    ),
                  if (barRevenue > 0)
                    PieChartSectionData(
                      value: barRevenue,
                      title:
                          '${(barRevenue / total * 100).toStringAsFixed(0)}%',
                      color: AppColors.primaryRed,
                      radius: 60,
                      titleStyle: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.cardSurface),
                    ),
                  if (guestRevenue > 0)
                    PieChartSectionData(
                      value: guestRevenue,
                      title:
                          '${(guestRevenue / total * 100).toStringAsFixed(0)}%',
                      color: AppColors.warning,
                      radius: 60,
                      titleStyle: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.cardSurface),
                    ),
                ],
                sectionsSpace: 3,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.success, label: 'Subscriptions'),
              const SizedBox(width: 16),
              _Legend(color: AppColors.primaryRed, label: 'Bar'),
              const SizedBox(width: 16),
              _Legend(color: AppColors.warning, label: 'Guests'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

// ── WhatsApp Dispatch ──────────────────────────────────────────────────────────
class _WhatsAppDispatchButton extends StatelessWidget {
  final String summary;
  const _WhatsAppDispatchButton({required this.summary});

  Future<void> _send(BuildContext context) async {
    final encoded = Uri.encodeComponent(summary);
    final uri = Uri.parse('https://wa.me/?text=$encoded');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('WhatsApp not available on this device'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF25D366), // WhatsApp green
          foregroundColor: AppColors.cardSurface,
        ),
        onPressed: () => _send(context),
        icon: const Icon(Icons.send_outlined),
        label: const Text('Send Report via WhatsApp'),
      ),
    );
  }
}
