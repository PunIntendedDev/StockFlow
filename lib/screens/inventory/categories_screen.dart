// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../services/database_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';
import '../../widgets/responsive_layout.dart';
import '../../theme.dart';
import '../../routes.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _db = DatabaseService();

  static const _accentColors = [
    AppColors.teal500,
    AppColors.violet500,
    AppColors.gold500,
    AppColors.teal600,
    AppColors.coral500,
  ];

  @override
  void initState() {
    super.initState();
    _db.addListener(_onDbChange);
  }

  @override
  void dispose() {
    _db.removeListener(_onDbChange);
    super.dispose();
  }

  void _onDbChange() { if (mounted) setState(() {}); }

  Future<void> _showAddEditDialog({Category? editing}) async {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final descCtrl = TextEditingController(text: editing?.description ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(editing == null ? 'Add Category' : 'Edit Category'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Category Name', prefixIcon: Icon(Icons.category_outlined)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description (optional)', prefixIcon: Icon(Icons.notes_rounded)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              if (editing == null) {
                await _db.addCategory(nameCtrl.text.trim(), descCtrl.text.trim());
              } else {
                await _db.updateCategory(editing.id, nameCtrl.text.trim(), descCtrl.text.trim());
              }
            },
            child: Text(editing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Category cat) async {
    final products = _db.getProducts().where((p) => p.categoryId == cat.id).toList();
    if (products.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot delete — ${products.length} product(s) use this category.'), backgroundColor: AppColors.red500),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "${cat.name}"? This cannot be undone.'),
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
    if (confirmed == true) await _db.deleteCategory(cat.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final categories = _db.getCategories();
    final cur = _db.currencySymbol;
    final pagePad = ResponsiveLayout.pagePadding(context);

    final totalItems = categories.fold<int>(0, (s, c) => s + c.productCount);
    final totalValuation = categories.fold<double>(0, (s, c) => s + c.valuation);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Category',
            onPressed: () => _showAddEditDialog(),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.scaffoldGradient(isDark)),
        child: categories.isEmpty
            ? EmptyState(
                icon: Icons.category_outlined,
                title: 'No categories yet',
                subtitle: 'Categories help you organize your inventory. Add one to get started.',
                buttonLabel: 'Add Category',
                onAction: () => _showAddEditDialog(),
              )
            : ResponsiveContent(
                padding: pagePad,
                child: ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 88),
                  children: [
                    // Summary stats
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.cardSurfaceGradient(isDark),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatChip(value: '${categories.length}', label: 'Categories', color: cs.primary),
                          Container(width: 1, height: 28, color: cs.outline),
                          _StatChip(value: '$totalItems', label: 'Total Items', color: AppColors.teal500),
                          Container(width: 1, height: 28, color: cs.outline),
                          _StatChip(value: '$cur${totalValuation.toStringAsFixed(0)}', label: 'Stock Value', color: AppColors.violet500),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SectionHeader(
                      title: 'All Categories',
                      subtitle: '${categories.length} group${categories.length == 1 ? '' : 's'} in your catalog',
                    ),
                    const SizedBox(height: 10),
                    ...categories.asMap().entries.map((entry) {
                      final i = entry.key;
                      final cat = entry.value;
                      final color = _accentColors[i % _accentColors.length];
                      return _CategoryTile(
                        category: cat,
                        color: color,
                        currency: cur,
                        isDark: isDark,
                        cs: cs,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.inventoryList),
                        onEdit: () => _showAddEditDialog(editing: cat),
                        onDelete: () => _confirmDelete(cat),
                      );
                    }),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Category'),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final Color color;
  final String currency;
  final bool isDark;
  final ColorScheme cs;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryTile({
    required this.category,
    required this.color,
    required this.currency,
    required this.isDark,
    required this.cs,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppTheme.cardSurfaceGradient(isDark),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          boxShadow: AppTheme.cardShadowColored(color),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.18), color.withOpacity(0.08)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.15)),
              ),
              child: Icon(Icons.category_rounded, size: 22, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: -0.2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category.description.isNotEmpty
                        ? category.description
                        : '${category.productCount} product${category.productCount == 1 ? '' : 's'}',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: color.withOpacity(0.18)),
                    ),
                    child: Text(
                      '${category.productCount} items',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$currency${category.valuation.toStringAsFixed(0)}',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: color),
                ),
                const SizedBox(height: 4),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_horiz_rounded, size: 20, color: cs.onSurfaceVariant),
                  padding: EdgeInsets.zero,
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 16), SizedBox(width: 8), Text('Edit')])),
                    PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.coral500), SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppColors.coral500))])),
                  ],
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'delete') onDelete();
                  },
                ),
              ],
            ),
          ],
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.lightTextSecondary)),
      ],
    );
  }
}
