import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/guest_models.dart';
import '../providers/guest_provider.dart';

/// Phase 1 – Dual-Zone Guest Check-In screen with dynamic fee display.
class GuestEntryScreen extends ConsumerStatefulWidget {
  const GuestEntryScreen({super.key});

  @override
  ConsumerState<GuestEntryScreen> createState() => _GuestEntryScreenState();
}

class _GuestEntryScreenState extends ConsumerState<GuestEntryScreen>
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
    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        title: const Text('Guest Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Guest Log',
            onPressed: () => context.go('/guests/log'),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(
              icon: Icon(Icons.credit_card_outlined),
              text: 'Cards Section',
            ),
            Tab(
              icon: Icon(Icons.people_outline),
              text: 'General Entry',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ZoneEntryView(zone: AppConstants.zoneCardsSection),
          _ZoneEntryView(zone: AppConstants.zoneGeneral),
        ],
      ),
    );
  }
}

class _ZoneEntryView extends ConsumerStatefulWidget {
  final String zone;
  const _ZoneEntryView({required this.zone});

  @override
  ConsumerState<_ZoneEntryView> createState() => _ZoneEntryViewState();
}

class _ZoneEntryViewState extends ConsumerState<_ZoneEntryView> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameCtrl = TextEditingController();
  final _guestMobileCtrl = TextEditingController();
  final _hostNameCtrl = TextEditingController();
  final _hostIdCtrl = TextEditingController();
  bool _loading = false;
  double? _liveFee;

  @override
  void initState() {
    super.initState();
    _fetchFee();
  }

  Future<void> _fetchFee() async {
    final fee = await ref
        .read(guestRepositoryProvider)
        .getFeeForToday(widget.zone);
    if (mounted) setState(() => _liveFee = fee);
  }

  Future<void> _checkIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final now = DateTime.now();
      final entry = GuestEntryModel(
        id: '',
        hostMemberId: _hostIdCtrl.text.trim(),
        hostMemberName: _hostNameCtrl.text.trim(),
        guestName: _guestNameCtrl.text.trim(),
        guestMobile: _guestMobileCtrl.text.trim(),
        idProof: AppConstants.aadhaarRedacted, // Privacy-first
        entryZone: widget.zone,
        entryFee: _liveFee ?? 0.0,
        checkInAt: now,
        dayOfWeek: AppConstants.weekDayNames[now.weekday],
      );
      await ref.read(guestRepositoryProvider).checkIn(entry);
      if (mounted) {
        _guestNameCtrl.clear();
        _guestMobileCtrl.clear();
        _hostNameCtrl.clear();
        _hostIdCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Guest checked in to ${widget.zone} – Fee: ${formatCurrency(_liveFee ?? 0)}'),
          backgroundColor: AppColors.success,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _guestNameCtrl.dispose();
    _guestMobileCtrl.dispose();
    _hostNameCtrl.dispose();
    _hostIdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayName = AppConstants.weekDayNames[now.weekday];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── HIGH-VISIBILITY FEE BANNER ─────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.event_available,
                            color: AppColors.cardSurface, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '$dayName — ${widget.zone}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.cardSurface.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _liveFee != null
                          ? 'Entry Fee: ${formatCurrency(_liveFee!)}'
                          : 'Loading fee…',
                      style: AppTextStyles.displayLarge
                          .copyWith(color: AppColors.cardSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Auto-fetched rate for today',
                      style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.cardSurface.withOpacity(0.7)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Check-In Form ─────────────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Host Member', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(children: [
                        TextFormField(
                          controller: _hostNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Host Member Name *',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _hostIdCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Host Member ID (optional)',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),

                    Text('Guest Information', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(children: [
                        TextFormField(
                          controller: _guestNameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Guest Full Name *',
                            prefixIcon: Icon(Icons.person_add_outlined),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _guestMobileCtrl,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          maxLength: 10,
                          decoration: const InputDecoration(
                            labelText: 'Guest Mobile *',
                            prefixText: '+91 ',
                            prefixIcon: Icon(Icons.phone_outlined),
                            counterText: '',
                          ),
                          validator: (v) =>
                              v == null || v.length != 10
                                  ? 'Enter valid 10-digit number'
                                  : null,
                        ),
                        const SizedBox(height: 14),
                        // Privacy-first ID notice
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.highlightBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.lock_outline,
                                  size: 16, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'ID proof captured and stored as "${AppConstants.aadhaarRedacted}" per privacy policy.',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _checkIn,
                        icon: _loading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.cardSurface))
                            : const Icon(Icons.how_to_reg_outlined),
                        label: Text(
                            'Check In – ${formatCurrency(_liveFee ?? 0)}'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Today's entries summary ───────────────────────────────────
              const SectionHeader(title: "Today's Entries"),
              const SizedBox(height: 10),
              Consumer(
                builder: (context, ref, _) {
                  final todayAsync = ref.watch(todayGuestEntriesProvider);
                  return todayAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) =>
                        Text('Error: $e', style: AppTextStyles.bodySmall),
                    data: (entries) {
                      final zoneEntries = entries
                          .where((e) => e.entryZone == widget.zone)
                          .toList();
                      if (zoneEntries.isEmpty) {
                        return const EmptyStateView(
                          icon: Icons.people_outline,
                          title: 'No entries yet today',
                        );
                      }
                      return Column(
                        children: zoneEntries
                            .take(5)
                            .map((e) => _EntryTile(entry: e))
                            .toList(),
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
  }
}

class _EntryTile extends StatelessWidget {
  final GuestEntryModel entry;
  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.person, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.guestName, style: AppTextStyles.labelLarge),
                Text(
                  'Host: ${entry.hostMemberName} · ${DateFormat('HH:mm').format(entry.checkInAt)}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Text(formatCurrency(entry.entryFee),
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primaryRed)),
        ],
      ),
    );
  }
}
