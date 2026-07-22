// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../services/database_service.dart';
import '../../theme.dart';
import '../../widgets/app_dropdown.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  Product? _editingProduct;
  bool _isLoading = false;
  bool _initialized = false;

  final _nameCtrl  = TextEditingController();
  final _skuCtrl   = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _costCtrl  = TextEditingController();
  final _qtyCtrl   = TextEditingController();
  final _threshCtrl= TextEditingController();
  final _imgCtrl   = TextEditingController();
  String? _selectedCatId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final productId = ModalRoute.of(context)?.settings.arguments as String?;
      if (productId != null) {
        _editingProduct = _db.getProductById(productId);
        if (_editingProduct != null) _populateFields(_editingProduct!);
      }
    }
  }

  void _populateFields(Product p) {
    _nameCtrl.text  = p.name;
    _skuCtrl.text   = p.sku;
    _priceCtrl.text = p.price.toStringAsFixed(2);
    _costCtrl.text  = p.cost.toStringAsFixed(2);
    _qtyCtrl.text   = '${p.quantity}';
    _threshCtrl.text= '${p.lowStockThreshold}';
    _imgCtrl.text   = p.imageUrl;
    _selectedCatId  = p.categoryId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _skuCtrl.dispose(); _priceCtrl.dispose();
    _costCtrl.dispose(); _qtyCtrl.dispose(); _threshCtrl.dispose(); _imgCtrl.dispose();
    super.dispose();
  }

  double get _margin => (double.tryParse(_priceCtrl.text) ?? 0) - (double.tryParse(_costCtrl.text) ?? 0);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a category.')));
      return;
    }
    setState(() => _isLoading = true);

    final product = Product(
      id: _editingProduct?.id ?? _db.getNextProductId(),
      name: _nameCtrl.text.trim(),
      sku: _skuCtrl.text.trim(),
      price: double.tryParse(_priceCtrl.text) ?? 0,
      cost: double.tryParse(_costCtrl.text) ?? 0,
      quantity: int.tryParse(_qtyCtrl.text) ?? 0,
      lowStockThreshold: int.tryParse(_threshCtrl.text) ?? 5,
      imageUrl: _imgCtrl.text.trim(),
      categoryId: _selectedCatId!,
    );

    try {
      if (_editingProduct != null) {
        await _db.updateProduct(product);
      } else {
        await _db.addProduct(product);
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editingProduct != null ? '${product.name} updated!' : '${product.name} added!'),
            backgroundColor: AppColors.emerald500,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.red500));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final categories = _db.getCategories();
    final isEditing = _editingProduct != null;
    final cur = _db.currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
        leading: const BackButton(),
        actions: [
          if (isEditing)
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: cs.error),
              onPressed: _confirmDelete,
              tooltip: 'Delete product',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            // Image preview
            if (_imgCtrl.text.isNotEmpty)
              Container(
                height: 160,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: Image.network(_imgCtrl.text, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),

            _sectionTitle('Basic Information', theme),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Product Name', prefixIcon: Icon(Icons.inventory_2_outlined)),
              validator: (v) => v == null || v.isEmpty ? 'Product name is required' : null,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(controller: _skuCtrl, decoration: const InputDecoration(labelText: 'SKU Code', prefixIcon: Icon(Icons.qr_code_rounded)))),
              const SizedBox(width: 12),
              Expanded(
                child: AppDropdown<String>(
                  value: _selectedCatId,
                  label: 'Category',
                  prefixIcon: Icons.category_outlined,
                  hint: 'Select category',
                  items: categories.map((c) => AppDropdownItem(
                    value: c.id,
                    label: c.name,
                    icon: Icons.label_outline_rounded,
                  )).toList(),
                  onChanged: (v) => setState(() => _selectedCatId = v),
                ),
              ),
            ]),
            const SizedBox(height: 24),

            _sectionTitle('Pricing', theme),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Retail Price', prefixText: '$cur '),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onChanged: (_) => setState(() {}),
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                controller: _costCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Cost Price', prefixText: '$cur '),
                onChanged: (_) => setState(() {}),
              )),
            ]),
            const SizedBox(height: 10),
            // Profit margin indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _margin >= 0 ? AppColors.emerald50 : AppColors.red50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(_margin >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      size: 18, color: _margin >= 0 ? AppColors.emerald600 : AppColors.red500),
                  const SizedBox(width: 8),
                  Text(
                    'Profit Margin: $cur${_margin.toStringAsFixed(2)} per unit',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _margin >= 0 ? AppColors.emerald600 : AppColors.red500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _sectionTitle('Stock Management', theme),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Current Quantity', prefixIcon: Icon(Icons.numbers_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                controller: _threshCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Low Stock Alert At', prefixIcon: Icon(Icons.warning_amber_outlined)),
              )),
            ]),
            const SizedBox(height: 24),

            _sectionTitle('Product Image', theme),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imgCtrl,
              decoration: InputDecoration(
                labelText: 'Image URL (optional)',
                prefixIcon: const Icon(Icons.image_outlined),
                suffixIcon: _imgCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () => setState(() => _imgCtrl.clear()))
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 32),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _save,
                icon: _isLoading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(isEditing ? Icons.save_rounded : Icons.add_rounded),
                label: Text(isEditing ? 'Save Changes' : 'Add Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, ThemeData theme) {
    return Row(children: [
      Container(width: 3, height: 18, decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    ]);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${_editingProduct!.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red500),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _db.deleteProduct(_editingProduct!.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_editingProduct!.name} deleted.'), backgroundColor: AppColors.red500),
      );
    }
  }
}
