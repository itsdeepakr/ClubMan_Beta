import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/member_model.dart';
import '../providers/member_provider.dart';

/// Digital re-registration / new member form – Phase 1 core.
class MemberFormScreen extends ConsumerStatefulWidget {
  final String? memberId; // null = create new
  const MemberFormScreen({super.key, this.memberId});

  @override
  ConsumerState<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends ConsumerState<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  bool _isActive = true;
  bool _loading = false;
  bool _isEdit = false;
  MemberModel? _existing;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.memberId != null;
    if (_isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final member = await ref
        .read(memberRepositoryProvider)
        .getMember(widget.memberId!);
    if (!mounted) return;
    setState(() {
      _existing = member;
      _nameCtrl.text = member.fullName;
      _ageCtrl.text = member.age.toString();
      _mobileCtrl.text = member.mobileNumber;
      _isActive = member.isActive;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final repo = ref.read(memberRepositoryProvider);
      if (_isEdit && _existing != null) {
        await repo.updateMember(
          _existing!.id,
          _existing!.copyWith(
            fullName: _nameCtrl.text.trim(),
            age: int.parse(_ageCtrl.text),
            mobileNumber: _mobileCtrl.text.trim(),
            isActive: _isActive,
          ),
        );
      } else {
        final now = DateTime.now();
        await repo.createMember(MemberModel(
          id: '',
          memberId: repo.generateMemberId(),
          fullName: _nameCtrl.text.trim(),
          age: int.parse(_ageCtrl.text),
          mobileNumber: _mobileCtrl.text.trim(),
          isActive: _isActive,
          joinedAt: now,
          updatedAt: now,
        ));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit
                ? 'Member updated successfully'
                : 'Member registered successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/members');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/members')),
        title: Text(_isEdit ? 'Edit Member' : 'Register New Member'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header Banner ──────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.highlightBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            color: AppColors.primaryRed),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _isEdit
                                ? 'Update the member\'s profile details below.'
                                : 'Complete this form to digitally register a member. All fields are required.',
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _FieldSection(title: 'Personal Information', children: [
                    // Full Name
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty
                              ? 'Full name is required'
                              : null,
                    ),
                    const SizedBox(height: 16),

                    // Age
                    TextFormField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Age *',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 18 || n > 120) {
                          return 'Enter a valid age (18–120)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Mobile
                    TextFormField(
                      controller: _mobileCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 10,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number *',
                        prefixIcon: Icon(Icons.phone_outlined),
                        prefixText: '+91 ',
                        counterText: '',
                      ),
                      validator: (v) =>
                          v == null || v.length != 10
                              ? 'Enter a valid 10-digit mobile number'
                              : null,
                    ),
                  ]),

                  const SizedBox(height: 20),

                  _FieldSection(title: 'Account Settings', children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: SwitchListTile(
                        title: const Text('Active Member'),
                        subtitle: Text(
                          _isActive
                              ? 'Member has full club access'
                              : 'Member access is suspended',
                          style: AppTextStyles.bodySmall,
                        ),
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ]),

                  const SizedBox(height: 32),

                  // Submit
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.cardSurface,
                              ),
                            )
                          : Text(_isEdit ? 'Save Changes' : 'Register Member'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go('/members'),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _FieldSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.headlineSmall),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }
}
