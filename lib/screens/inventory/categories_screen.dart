// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../services/database_service.dart';
import '../../widgets/empty_state.dart';
import '../../theme.dart';
import '../../routes.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _db = DatabaseService();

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
                await _db.addCategory(
                  nameCtrl.text.trim(),
                  descCtrl.text.trim(),
                );
              } else {
                await _db.updateCategory(
                  editing.id,
                  nameCtrl.text.trim(),
                  descCtrl.text.trim(),
                );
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

    return Scaffold(
      appBar: AppBar(title: const Text('Categories'), leading: const BackButton()),
      body: categories.isEmpty
          ? EmptyState(
              icon: Icons.category_outlined,
              title: 'No categories yet',
              subtitle: 'Categories help you organize your inventory. Add one to get started.',
              buttonLabel: 'Add Category',
              onAction: () => _showAddEditDialog(),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 1.15, crossAxisSpacing: 12, mainAxisSpacing: 12,
              ),
              itemCount: categories.length,
              itemBuilder: (ctx, i) {
                final cat = categories[i];
                final cardColors = [AppColors.indigo500, AppColors.violet500, AppColors.emerald500, AppColors.amber500, AppColors.red400];
                final color = cardColors[i % cardColors.length];

                return GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.inventoryList),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                              child: Icon(Icons.category_rounded, size: 22, color: color),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert_rounded, size: 18, color: cs.outline),
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 16), SizedBox(width: 8), Text('Edit')])),
                                PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 16, color: cs.error), const SizedBox(width: 8), const Text('Delete', style: TextStyle(color: AppColors.red500))])),
                              ],
                              onSelected: (v) {
                                if (v == 'edit') _showAddEditDialog(editing: cat);
                                if (v == 'delete') _confirmDelete(cat);
                              },
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${cat.productCount} items', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                            Text('$cur${cat.valuation.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Category'),
      ),
    );
  }
}
