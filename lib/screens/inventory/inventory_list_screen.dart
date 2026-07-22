import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../services/database_service.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../widgets/stock_badge.dart';
import '../../widgets/empty_state.dart';
import '../../theme.dart';
import '../../routes.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key});

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  final _db = DatabaseService();
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedCategoryId = 'all';
  String _sortBy = 'Name A-Z';
  bool _onlyLowStock = false;
  bool _isGrid = false;

  @override
  void initState() {
    super.initState();
    _db.addListener(_onDbChange);
  }

  @override
  void dispose() {
    _db.removeListener(_onDbChange);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onDbChange() { if (mounted) setState(() {}); }

  List<Product> _getFiltered() {
    final all = _db.getProducts();
    List<Product> result = all.where((p) {
      final q = _searchQuery.toLowerCase();
      return (p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q))
          && (_selectedCategoryId == 'all' || p.categoryId == _selectedCategoryId)
          && (!_onlyLowStock || p.isLowStock);
    }).toList();

    switch (_sortBy) {
      case 'Name A-Z': result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())); break;
      case 'Price ↑': result.sort((a, b) => a.price.compareTo(b.price)); break;
      case 'Price ↓': result.sort((a, b) => b.price.compareTo(a.price)); break;
      case 'Stock ↑': result.sort((a, b) => a.quantity.compareTo(b.quantity)); break;
      case 'Stock ↓': result.sort((a, b) => b.quantity.compareTo(a.quantity)); break;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final categories = _db.getCategories();
    final filtered = _getFiltered();
    final all = _db.getProducts();
    final cur = _db.currencySymbol;

    // Stats
    final totalValue = all.fold<double>(0.0, (s, p) => s + p.price * p.quantity);
    final lowCount = all.where((p) => p.isLowStock).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: Icon(_onlyLowStock ? Icons.warning_amber_rounded : Icons.warning_amber_outlined, color: _onlyLowStock ? AppColors.amber500 : null),
            tooltip: 'Low Stock Filter',
            onPressed: () => setState(() => _onlyLowStock = !_onlyLowStock),
          ),
          IconButton(
            icon: Icon(_isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort',
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (ctx) => ['Name A-Z', 'Price ↑', 'Price ↓', 'Stock ↑', 'Stock ↓'].map((o) =>
              PopupMenuItem(
                value: o,
                child: Row(children: [
                  if (_sortBy == o) Icon(Icons.check_rounded, size: 16, color: cs.primary),
                  SizedBox(width: _sortBy == o ? 8 : 24),
                  Text(o),
                ]),
              )
            ).toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Bar
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatChip(value: '${all.length}', label: 'Products', color: cs.primary),
                Container(width: 1, height: 28, color: cs.outline),
                _StatChip(value: '$cur${totalValue.toStringAsFixed(0)}', label: 'Total Value', color: AppColors.emerald500),
                Container(width: 1, height: 28, color: cs.outline),
                _StatChip(value: '$lowCount', label: 'Low Stock', color: lowCount > 0 ? AppColors.amber500 : AppColors.emerald500),
              ],
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by name or SKU...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); })
                    : null,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),

          // Category Chips
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: categories.length + 1,
              itemBuilder: (ctx, i) {
                final isAll = i == 0;
                final catId = isAll ? 'all' : categories[i - 1].id;
                final catName = isAll ? 'All' : categories[i - 1].name;
                final isSelected = _selectedCategoryId == catId;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(catName),
                    onSelected: (_) => setState(() => _selectedCategoryId = catId),
                  ),
                );
              },
            ),
          ),

          // Product list or grid
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: _searchQuery.isNotEmpty ? 'No products found' : 'No products yet',
                    subtitle: _searchQuery.isNotEmpty ? 'Try a different search term.' : 'Add your first product to get started.',
                    buttonLabel: 'Add Product',
                    onAction: () => Navigator.pushNamed(context, AppRoutes.addEditProduct),
                  )
                : _isGrid
                    ? _buildGrid(filtered, categories, isDark, cs, cur)
                    : _buildList(filtered, categories, isDark, cs, cur),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addEditProduct),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
      ),
      bottomNavigationBar: const AnimatedBottomNav(currentIndex: 1),
    );
  }

  Widget _buildList(List<Product> products, List<Category> cats, bool isDark, ColorScheme cs, String cur) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      itemCount: products.length,
      itemBuilder: (ctx, i) {
        final p = products[i];
        final cat = cats.firstWhere((c) => c.id == p.categoryId, orElse: () => Category(id: '', name: 'General', description: '', productCount: 0, valuation: 0));
        return GestureDetector(
          onTap: () => Navigator.pushNamed(ctx, AppRoutes.productDetails, arguments: p.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Row(
              children: [
                // Product image / avatar
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 60, height: 60,
                    child: p.imageUrl.isNotEmpty
                        ? Image.network(p.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _ProductAvatar(p.name, cs))
                        : _ProductAvatar(p.name, cs),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(6)),
                          child: Text(cat.name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.primary)),
                        ),
                        const SizedBox(width: 6),
                        Text('SKU: ${p.sku}', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                      ]),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('$cur${p.price.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cs.primary)),
                          StockBadge(quantity: p.quantity, threshold: p.lowStockThreshold),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: cs.outline),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Product> products, List<Category> cats, bool isDark, ColorScheme cs, String cur) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 0.78, crossAxisSpacing: 10, mainAxisSpacing: 10,
      ),
      itemCount: products.length,
      itemBuilder: (ctx, i) {
        final p = products[i];
        return GestureDetector(
          onTap: () => Navigator.pushNamed(ctx, AppRoutes.productDetails, arguments: p.id),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    height: 110, width: double.infinity,
                    child: p.imageUrl.isNotEmpty
                        ? Image.network(p.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _ProductAvatar(p.name, cs, size: 40))
                        : _ProductAvatar(p.name, cs, size: 40),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Text('$cur${p.price.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cs.primary)),
                      const SizedBox(height: 6),
                      StockBadge(quantity: p.quantity, threshold: p.lowStockThreshold),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProductAvatar extends StatelessWidget {
  final String name;
  final ColorScheme cs;
  final double size;
  const _ProductAvatar(this.name, this.cs, {this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cs.primaryContainer,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(fontSize: size * 0.8, fontWeight: FontWeight.w800, color: cs.primary),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatChip({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.lightTextSecondary)),
    ]);
  }
}
