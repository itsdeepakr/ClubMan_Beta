import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/guest_models.dart';
import '../providers/guest_provider.dart';

class GuestLogScreen extends ConsumerWidget {
  const GuestLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAsync = ref.watch(todayGuestEntriesProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/guests')),
        title: const Text("Today's Guest Log"),
      ),
      body: todayAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryRed)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return const EmptyStateView(
              icon: Icons.people_outline,
              title: 'No guests checked in today',
            );
          }
          // Tally
          final total = entries.length;
          final cardsCount = entries
              .where((e) => e.entryZone == 'Cards Section')
              .length;
          final generalCount = entries
              .where((e) => e.entryZone == 'General')
              .length;
          final totalFees = entries.fold<double>(
              0.0, (sum, e) => sum + e.entryFee);

          return Column(
            children: [
              // KPI row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    KpiCard(title: 'Total Guests', value: total.toString(),
                        icon: Icons.people),
                    const SizedBox(width: 10),
                    KpiCard(title: 'Cards Section', value: cardsCount.toString(),
                        icon: Icons.credit_card_outlined,
                        iconColor: AppColors.primaryRed),
                    const SizedBox(width: 10),
                    KpiCard(title: 'General Entry', value: generalCount.toString(),
                        icon: Icons.people_outline,
                        iconColor: AppColors.warning),
                    const SizedBox(width: 10),
                    KpiCard(title: 'Fees Collected',
                        value: formatCurrency(totalFees),
                        icon: Icons.currency_rupee,
                        iconColor: AppColors.success,
                        valueColor: AppColors.success),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _GuestLogCard(entry: entries[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GuestLogCard extends StatelessWidget {
  final GuestEntryModel entry;
  const _GuestLogCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isCards = entry.entryZone == 'Cards Section';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCards
                  ? AppColors.primaryRedLight
                  : AppColors.warningLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isCards ? Icons.credit_card_outlined : Icons.people_outline,
              color: isCards ? AppColors.primaryRed : AppColors.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.guestName, style: AppTextStyles.labelLarge),
                Text('Host: ${entry.hostMemberName}',
                    style: AppTextStyles.bodySmall),
                Text(
                  '${entry.entryZone} · ${entry.dayOfWeek} · ${DateFormat('HH:mm a').format(entry.checkInAt)}',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Text(formatCurrency(entry.entryFee),
              style: AppTextStyles.kpiMedium
                  .copyWith(color: AppColors.primaryRed)),
        ],
      ),
    );
  }
}
