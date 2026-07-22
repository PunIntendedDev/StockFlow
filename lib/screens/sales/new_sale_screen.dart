// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../models/sale.dart';
import '../../services/database_service.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../theme.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final _db = DatabaseService();
  final List<SaleItem> _cart = [];
  double _discount = 0.0;
  String _paymentMethod = 'Cash';
  String _searchQuery = '';
  bool _showCheckoutSuccess = false;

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

  double get _subtotal => _cart.fold(0.0, (s, i) => s + i.totalPrice);
  double get _tax => _subtotal * _db.taxRate;
  double get _total => (_subtotal + _tax - _discount).clamp(0.0, 999999.0);
  int get _cartTotal => _cart.fold(0, (s, i) => s + i.quantity);

  void _addToCart(Product p) {
    if (p.quantity == 0) {
      _snack('Out of stock!', color: AppColors.red500);
      return;
    }
    setState(() {
      final i = _cart.indexWhere((e) => e.product.id == p.id);
      if (i != -1) {
        if (_cart[i].quantity >= p.quantity) {
          _snack('Stock limit reached!', color: AppColors.amber500);
          return;
        }
        _cart[i].quantity++;
      } else {
        _cart.add(SaleItem(product: p, quantity: 1));
      }
    });
  }

  void _removeFromCart(SaleItem item) {
    setState(() {
      if (item.quantity > 1) {
        item.quantity--;
      } else {
        _cart.removeWhere((e) => e.product.id == item.product.id);
      }
    });
  }

  void _removeItemCompletely(SaleItem item) {
    setState(() => _cart.removeWhere((e) => e.product.id == item.product.id));
  }

  void _snack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) return;
    await _db.recordSale(List.from(_cart), _discount, _paymentMethod);
    setState(() {
      _showCheckoutSuccess = true;
      _cart.clear();
      _discount = 0.0;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _showCheckoutSuccess = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 700;
    final cur = _db.currencySymbol;

    if (_showCheckoutSuccess) return _successView(theme, cs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Terminal'),
        actions: [
          if (_cartTotal > 0)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: cs.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Icon(Icons.shopping_cart_rounded, size: 16, color: cs.primary),
                  const SizedBox(width: 4),
                  Text('$_cartTotal item${_cartTotal != 1 ? 's' : ''}', style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary, fontSize: 13)),
                ],
              ),
            ),
        ],
      ),
      body: isWide ? _wideLayout(isDark, cs, cur) : _narrowLayout(isDark, cs, cur),
      bottomNavigationBar: const AnimatedBottomNav(currentIndex: 2),
    );
  }

  Widget _wideLayout(bool isDark, ColorScheme cs, String cur) {
    return Row(
      children: [
        Expanded(flex: 5, child: _productBrowser(isDark, cs)),
        Container(width: 1, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        Expanded(flex: 4, child: _cartPanel(isDark, cs, cur)),
      ],
    );
  }

  Widget _narrowLayout(bool isDark, ColorScheme cs, String cur) {
    return Column(
      children: [
        Expanded(child: _cart.isEmpty ? _productBrowser(isDark, cs) : _cartPanel(isDark, cs, cur)),
        if (_cart.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: TextButton.icon(
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Add More Items'),
              onPressed: () => setState(() {}),
            ),
          ),
      ],
    );
  }

  Widget _productBrowser(bool isDark, ColorScheme cs) {
    final products = _db.getProducts().where((p) {
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(hintText: 'Search products...', prefixIcon: Icon(Icons.search_rounded)),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('No products found.'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180, childAspectRatio: 0.85, crossAxisSpacing: 10, mainAxisSpacing: 10,
                  ),
                  itemCount: products.length,
                  itemBuilder: (ctx, i) {
                    final p = products[i];
                    final inCart = _cart.where((e) => e.product.id == p.id).fold(0, (s, e) => s + e.quantity);
                    return GestureDetector(
                      onTap: () => _addToCart(p),
                      child: Container(
                        decoration: BoxDecoration(
                          color: inCart > 0
                              ? cs.primary.withOpacity(0.08)
                              : (isDark ? AppColors.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: inCart > 0 ? cs.primary.withOpacity(0.4) : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                              child: SizedBox(
                                height: 90, width: double.infinity,
                                child: p.imageUrl.isNotEmpty
                                    ? Image.network(p.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _ProductThumb(p.name, cs))
                                    : _ProductThumb(p.name, cs),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${_db.currencySymbol}${p.price.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary, fontSize: 13)),
                                      if (inCart > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(10)),
                                          child: Text('×$inCart', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                        )
                                      else if (p.quantity == 0)
                                        const Text('Out', style: TextStyle(color: AppColors.red500, fontSize: 11, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _cartPanel(bool isDark, ColorScheme cs, String cur) {
    return Column(
      children: [
        // Cart items
        Expanded(
          child: _cart.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 52, color: cs.outline),
                      const SizedBox(height: 12),
                      Text('Cart is empty', style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  itemCount: _cart.length,
                  itemBuilder: (ctx, i) {
                    final item = _cart[i];
                    return Dismissible(
                      key: ValueKey(item.product.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        decoration: BoxDecoration(color: AppColors.red50, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.delete_outline_rounded, color: AppColors.red500),
                      ),
                      onDismissed: (_) => _removeItemCompletely(item),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  Text('$cur${item.product.price.toStringAsFixed(2)} each', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                GestureDetector(onTap: () => _removeFromCart(item), child: Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.red50, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.remove_rounded, size: 16, color: AppColors.red500))),
                                Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                                GestureDetector(onTap: () => _addToCart(item.product), child: Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add_rounded, size: 16, color: AppColors.emerald600))),
                                const SizedBox(width: 12),
                                Text('$cur${item.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Totals + Checkout
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Payment method
              Row(
                children: ['Cash', 'Card', 'Wallet'].map((m) {
                  final icons = {'Cash': Icons.money_rounded, 'Card': Icons.credit_card_rounded, 'Wallet': Icons.wallet_rounded};
                  final isSelected = _paymentMethod == m;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _paymentMethod = m),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(right: m != 'Wallet' ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.primary.withOpacity(0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isSelected ? cs.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Icon(icons[m]!, size: 18, color: isSelected ? cs.primary : cs.onSurfaceVariant),
                            const SizedBox(height: 3),
                            Text(m, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? cs.primary : cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              _totalRow('Subtotal', '$cur${_subtotal.toStringAsFixed(2)}'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Discount ($cur):', style: const TextStyle(fontSize: 13)),
                  SizedBox(
                    width: 72, height: 28,
                    child: TextField(
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), isDense: true),
                      style: const TextStyle(fontSize: 13),
                      onChanged: (v) => setState(() => _discount = double.tryParse(v) ?? 0),
                    ),
                  ),
                ],
              ),
              _totalRow('Tax (${(_db.taxRate * 100).toStringAsFixed(0)}%)', '$cur${_tax.toStringAsFixed(2)}'),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text('$cur${_total.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: cs.primary)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _cart.isEmpty ? null : _checkout,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text('Confirm Payment • $cur${_total.toStringAsFixed(2)}'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _totalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: const TextStyle(fontSize: 13)), Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))],
      ),
    );
  }

  Widget _successView(ThemeData theme, ColorScheme cs) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100, height: 100,
              decoration: const BoxDecoration(color: AppColors.emerald50, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.emerald500, size: 56),
            ),
            const SizedBox(height: 24),
            Text('Sale Complete!', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Payment received. Stock updated.', style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _ProductThumb extends StatelessWidget {
  final String name;
  final ColorScheme cs;
  const _ProductThumb(this.name, this.cs);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cs.primaryContainer,
      child: Center(
        child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.primary)),
      ),
    );
  }
}
