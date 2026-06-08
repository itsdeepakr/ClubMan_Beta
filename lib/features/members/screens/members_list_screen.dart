import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/member_model.dart';
import '../providers/member_provider.dart';

class MembersListScreen extends ConsumerStatefulWidget {
  const MembersListScreen({super.key});

  @override
  ConsumerState<MembersListScreen> createState() => _MembersListScreenState();
}

class _MembersListScreenState extends ConsumerState<MembersListScreen> {
  String _search = '';
  String _filterStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        title: const Text('Members'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            tooltip: 'Register New Member',
            onPressed: () => context.go('/members/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search & Filter Bar ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _search = v.toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Search by name or member ID…',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Active', 'Inactive']
                        .map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(f),
                              selected: _filterStatus == f,
                              onSelected: (_) =>
                                  setState(() => _filterStatus = f),
                              selectedColor: AppColors.primaryRedLight,
                              checkmarkColor: AppColors.primaryRed,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),

          // ── Members List ───────────────────────────────────────────────────
          Expanded(
            child: membersAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryRed)),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (members) {
                final filtered = members.where((m) {
                  final matchSearch = _search.isEmpty ||
                      m.fullName.toLowerCase().contains(_search) ||
                      m.memberId.toLowerCase().contains(_search);
                  final matchStatus = _filterStatus == 'All' ||
                      (m.isActive && _filterStatus == 'Active') ||
                      (!m.isActive && _filterStatus == 'Inactive');
                  return matchSearch && matchStatus;
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.people_outline,
                    title: 'No members found',
                    subtitle: 'Register a new member to get started.',
                    action: ElevatedButton.icon(
                      onPressed: () => context.go('/members/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('Register Member'),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _MemberCard(member: filtered[i]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/members/new'),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Register'),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final MemberModel member;
  const _MemberCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/members/${member.id}'),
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
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primaryRedLight,
              child: Text(
                member.fullName.isNotEmpty
                    ? member.fullName[0].toUpperCase()
                    : '?',
                style: AppTextStyles.headlineMedium
                    .copyWith(color: AppColors.primaryRed),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.fullName,
                      style: AppTextStyles.headlineSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(member.memberId,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
                  Text(member.mobileNumber,
                      style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusBadge(member.isActive ? 'Active' : 'Inactive'),
                const SizedBox(height: 6),
                Text('₹${member.walletBalance.toStringAsFixed(0)}',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.success)),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
