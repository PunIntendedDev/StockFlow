// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../services/database_service.dart';
import '../../widgets/stock_badge.dart';
import '../../widgets/empty_state.dart';
import '../../theme.dart';
import '../../routes.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _db = DatabaseService();
  Product? _product;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _db.addListener(_onDbChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final id = ModalRoute.of(context)?.settings.arguments as String?;
      if (id != null) _product = _db.getProductById(id);
    }
  }

  @override
  void dispose() {
    _db.removeListener(_onDbChange);
    super.dispose();
  }

  void _onDbChange() {
    if (mounted && _product != null) {
      setState(() => _product = _db.getProductById(_product!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Product not found',
          subtitle: 'This product may have been removed or is no longer available.',
        ),
      );
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final p = _product!;
    final cur = _db.currencySymbol;
    final cat = _db.getCategories().firstWhere((c) => c.id == p.categoryId, orElse: () => Category(id: '', name: 'General', description: '', productCount: 0, valuation: 0));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero image app bar
          SliverAppBar(
            expandedHeight: p.imageUrl.isNotEmpty ? 260 : 180,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.addEditProduct, arguments: p.id),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                onPressed: _confirmDelete,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: p.imageUrl.isNotEmpty
                  ? Image.network(p.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _HeroFallback(p.name, cs))
                  : _HeroFallback(p.name, cs),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Category
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(p.name, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(8)),
                        child: Text(cat.name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('SKU: ${p.sku}', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),

                  // Stock status
                  StockBadge(quantity: p.quantity, threshold: p.lowStockThreshold),
                  const SizedBox(height: 24),

                  // Metrics Row
                  Row(
                    children: [
                      _MetricCard(label: 'Retail Price', value: '$cur${p.price.toStringAsFixed(2)}', color: cs.primary, icon: Icons.sell_rounded),
                      const SizedBox(width: 12),
                      _MetricCard(label: 'Cost Price', value: '$cur${p.cost.toStringAsFixed(2)}', color: AppColors.amber500, icon: Icons.receipt_long_outlined),
                      const SizedBox(width: 12),
                      _MetricCard(label: 'Profit/unit', value: '$cur${p.profitMargin.toStringAsFixed(2)}', color: AppColors.emerald500, icon: Icons.trending_up_rounded),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Stock adjustment
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Adjust Stock', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('Low stock alert: ${p.lowStockThreshold} units', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _AdjustBtn(icon: Icons.remove_rounded, color: AppColors.red500, onTap: () => _adjust(-1)),
                            Container(
                              width: 80,
                              alignment: Alignment.center,
                              child: Text('${p.quantity}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.primary)),
                            ),
                            _AdjustBtn(icon: Icons.add_rounded, color: AppColors.emerald500, onTap: () => _adjust(1)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: OutlinedButton(onPressed: () => _adjustBy(-5), child: const Text('-5'))),
                            const SizedBox(width: 8),
                            Expanded(child: OutlinedButton(onPressed: () => _adjustBy(-10), child: const Text('-10'))),
                            const SizedBox(width: 8),
                            Expanded(child: ElevatedButton(onPressed: () => _adjustBy(5), child: const Text('+5'))),
                            const SizedBox(width: 8),
                            Expanded(child: ElevatedButton(onPressed: () => _adjustBy(10), child: const Text('+10'))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Additional info
                  _InfoTile(label: 'Total Stock Value', value: '$cur${(p.price * p.quantity).toStringAsFixed(2)}', icon: Icons.account_balance_wallet_outlined, cs: cs),
                  const SizedBox(height: 8),
                  _InfoTile(label: 'Category', value: cat.name, icon: Icons.category_outlined, cs: cs),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addEditProduct, arguments: p.id),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Edit Product'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _adjust(int delta) => _adjustBy(delta);

  void _adjustBy(int delta) {
    if (_product == null) return;
    final newQty = (_product!.quantity + delta).clamp(0, 99999);
    setState(() => _product = _product!.copyWith(quantity: newQty));
    _db.updateProduct(_product!.copyWith(quantity: newQty));
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "${_product!.name}"? This cannot be undone.'),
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
      await _db.deleteProduct(_product!.id);
      Navigator.pop(context);
    }
  }
}

class _HeroFallback extends StatelessWidget {
  final String name;
  final ColorScheme cs;
  const _HeroFallback(this.name, this.cs);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: cs.primary),
      child: Center(
        child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w800, color: Colors.white)),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _MetricCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
          ],
        ),
      ),
    );
  }
}

class _AdjustBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _AdjustBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final ColorScheme cs;
  const _InfoTile({required this.label, required this.value, required this.icon, required this.cs});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, fontSize: 13)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        ],
      ),
    );
  }
}