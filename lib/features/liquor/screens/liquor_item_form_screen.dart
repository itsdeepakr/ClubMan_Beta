import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../models/liquor_models.dart';
import '../providers/liquor_provider.dart';

class LiquorItemFormScreen extends ConsumerStatefulWidget {
  final String? itemId;
  const LiquorItemFormScreen({super.key, this.itemId});

  @override
  ConsumerState<LiquorItemFormScreen> createState() =>
      _LiquorItemFormScreenState();
}

class _LiquorItemFormScreenState extends ConsumerState<LiquorItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _mrpCtrl = TextEditingController();
  final _clubPriceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  String _category = 'Whisky';
  String _unit = 'Bottle';
  bool _available = true;
  bool _loading = false;
  bool _isEdit = false;

  static const _categories = ['Whisky', 'Beer', 'Wine', 'Rum', 'Vodka', 'Gin', 'Brandy', 'Others'];
  static const _units = ['Bottle', 'Can', 'Peg'];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.itemId != null;
    if (_isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final item = await ref.read(liquorRepositoryProvider).getItem(widget.itemId!);
    if (!mounted) return;
    setState(() {
      _nameCtrl.text = item.name;
      _brandCtrl.text = item.brand;
      _mrpCtrl.text = item.mrpPrice.toString();
      _clubPriceCtrl.text = item.clubPrice.toString();
      _stockCtrl.text = item.currentStock.toString();
      _category = item.category;
      _unit = item.unit;
      _available = item.isAvailable;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final item = LiquorItemModel(
        id: widget.itemId ?? '',
        name: _nameCtrl.text.trim(),
        brand: _brandCtrl.text.trim(),
        category: _category,
        mrpPrice: double.parse(_mrpCtrl.text),
        clubPrice: double.parse(_clubPriceCtrl.text),
        currentStock: int.parse(_stockCtrl.text),
        openingStock: int.parse(_stockCtrl.text),
        unit: _unit,
        isAvailable: _available,
      );
      await ref.read(liquorRepositoryProvider).upsertItem(item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Item updated' : 'Item added'),
          backgroundColor: AppColors.success,
        ));
        context.go('/liquor');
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
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _mrpCtrl.dispose();
    _clubPriceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/liquor')),
        title: Text(_isEdit ? 'Edit Liquor Item' : 'Add Liquor Item'),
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
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border)),
                    child: Column(children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Item Name *',
                          prefixIcon: Icon(Icons.liquor_outlined),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _brandCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Brand *',
                          prefixIcon: Icon(Icons.branding_watermark_outlined),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: _category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: _categories
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _category = v!),
                      ),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                          child: TextFormField(
                            controller: _mrpCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'MRP (₹) *',
                              prefixText: '₹ ',
                            ),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              return n == null || n <= 0 ? 'Enter valid price' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _clubPriceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Club Price (₹) *',
                              prefixText: '₹ ',
                            ),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              if (n == null || n <= 0) return 'Enter valid price';
                              final mrp = double.tryParse(_mrpCtrl.text) ?? 0;
                              if (n > mrp) return 'Must be ≤ MRP';
                              return null;
                            },
                          ),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                          child: TextFormField(
                            controller: _stockCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Opening Stock *',
                              prefixIcon: Icon(Icons.inventory_2_outlined),
                            ),
                            validator: (v) {
                              final n = int.tryParse(v ?? '');
                              return n == null ? 'Enter valid number' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _unit,
                            decoration: const InputDecoration(labelText: 'Unit'),
                            items: _units
                                .map((u) =>
                                    DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (v) => setState(() => _unit = v!),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      SwitchListTile(
                        title: const Text('Available for order'),
                        value: _available,
                        onChanged: (v) => setState(() => _available = v),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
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
                                  color: AppColors.cardSurface))
                          : Text(_isEdit ? 'Save Changes' : 'Add Item'),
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
