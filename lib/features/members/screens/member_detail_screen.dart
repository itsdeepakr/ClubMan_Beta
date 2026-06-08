import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../guests/providers/guest_provider.dart';
import '../providers/member_provider.dart';

class MemberDetailScreen extends ConsumerWidget {
  final String memberId;
  const MemberDetailScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberAsync = ref.watch(memberDetailProvider(memberId));
    final guestsAsync = ref.watch(memberGuestHistoryProvider(memberId));

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/members')),
        title: const Text('Member Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.go('/members/$memberId/edit'),
          ),
        ],
      ),
      body: memberAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryRed)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (member) {
          if (member == null) {
            return const EmptyStateView(
              icon: Icons.person_off_outlined,
              title: 'Member not found',
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Profile Card ─────────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundColor: AppColors.primaryRedLight,
                                child: Text(
                                  member.fullName.isNotEmpty
                                      ? member.fullName[0].toUpperCase()
                                      : '?',
                                  style: AppTextStyles.displayMedium
                                      .copyWith(color: AppColors.primaryRed),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(member.fullName,
                                        style: AppTextStyles.headlineLarge),
                                    const SizedBox(height: 4),
                                    Text(member.memberId,
                                        style: AppTextStyles.bodySmall.copyWith(
                                            color: AppColors.textSecondary)),
                                    const SizedBox(height: 4),
                                    StatusBadge(
                                        member.isActive ? 'Active' : 'Inactive'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 12),
                          _DetailRow(
                              icon: Icons.cake_outlined,
                              label: 'Age',
                              value: '${member.age} years'),
                          _DetailRow(
                              icon: Icons.phone_outlined,
                              label: 'Mobile',
                              value: '+91 ${member.mobileNumber}'),
                          _DetailRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'Joined',
                              value: DateFormat('d MMM yyyy')
                                  .format(member.joinedAt)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Wallet KPI ───────────────────────────────────────────
                    KpiCard(
                      title: 'Wallet Balance',
                      value: formatCurrency(member.walletBalance),
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppColors.success,
                      valueColor: AppColors.success,
                    ),
                    const SizedBox(height: 16),

                    // ── QR Code (Phase 2 – shown greyed if no QR data) ───────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'Member QR Code'),
                          const SizedBox(height: 16),
                          Center(
                            child: QrImageView(
                              data: member.qrCodeData ??
                                  'clubman:member:${member.memberId}',
                              version: QrVersions.auto,
                              size: 160,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.textPrimary,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              member.memberId,
                              style: AppTextStyles.labelMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Guest History ─────────────────────────────────────────
                    const SectionHeader(title: 'Guest History'),
                    const SizedBox(height: 12),
                    guestsAsync.when(
                      loading: () => const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primaryRed)),
                      error: (e, _) => Text('Error loading guests: $e'),
                      data: (entries) {
                        if (entries.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.group_outlined,
                            title: 'No guests brought yet',
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final g = entries[i];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cardSurface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.person_outline,
                                      color: AppColors.textSecondary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(g.guestName,
                                            style: AppTextStyles.labelLarge),
                                        Text(
                                          '${g.entryZone} · ${DateFormat('d MMM yyyy').format(g.checkInAt)}',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(formatCurrency(g.entryFee),
                                      style: AppTextStyles.labelMedium),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text('$label:', style: AppTextStyles.bodySmall),
          const SizedBox(width: 8),
          Text(value, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
