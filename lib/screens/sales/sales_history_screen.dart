import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/sale.dart';
import '../../services/database_service.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../widgets/empty_state.dart';
import '../../theme.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final _db = DatabaseService();
  String _filter = 'All';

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

  List<Sale> _filtered() {
    final all = _db.getSales();
    if (_filter == 'All') return all;
    return all.where((s) => s.paymentMethod == _filter).toList();
  }

  Map<String, List<Sale>> _grouped(List<Sale> sales) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));

    final groups = <String, List<Sale>>{};
    for (final s in sales) {
      final String key;
      if (s.dateTime.isAfter(todayStart)) {
        key = 'Today';
      } else if (s.dateTime.isAfter(yesterdayStart)) {
        key = 'Yesterday';
      } else if (s.dateTime.isAfter(weekStart)) {
        key = 'This Week';
      } else {
        key = DateFormat.yMMMM().format(s.dateTime);
      }
      groups.putIfAbsent(key, () => []).add(s);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final sales = _filtered();
    final grouped = _grouped(sales);
    final cur = _db.currencySymbol;
    final totalRev = sales.fold(0.0, (s, e) => s + e.total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales History'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list_rounded),
            tooltip: 'Filter by payment',
            onSelected: (v) => setState(() => _filter = v),
            itemBuilder: (ctx) => ['All', 'Cash', 'Card', 'Wallet'].map((m) =>
              PopupMenuItem(
                value: m,
                child: Row(children: [
                  if (_filter == m) Icon(Icons.check_rounded, size: 16, color: cs.primary),
                  SizedBox(width: _filter == m ? 8 : 24),
                  Text(m),
                ]),
              ),
            ).toList(),
          ),
        ],
      ),
      body: sales.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No sales yet',
              subtitle: 'Complete your first sale in the POS terminal to see history here.',
            )
          : Column(
              children: [
                // Summary bar
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _SummaryChip(value: '${sales.length}', label: 'Transactions', color: cs.primary),
                      Container(width: 1, height: 28, color: cs.outline),
                      _SummaryChip(value: '$cur${totalRev.toStringAsFixed(2)}', label: 'Total Revenue', color: AppColors.emerald500),
                      Container(width: 1, height: 28, color: cs.outline),
                      _SummaryChip(value: '$cur${sales.isEmpty ? '0.00' : (totalRev / sales.length).toStringAsFixed(2)}', label: 'Avg. Ticket', color: AppColors.violet500),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: grouped.keys.length,
                    itemBuilder: (ctx, gi) {
                      final groupKey = grouped.keys.elementAt(gi);
                      final groupSales = grouped[groupKey]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Text(groupKey, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: cs.onSurfaceVariant)),
                                const SizedBox(width: 8),
                                Expanded(child: Divider(color: cs.outline.withOpacity(0.4))),
                                const SizedBox(width: 8),
                                Text('${groupSales.length} sale${groupSales.length != 1 ? 's' : ''}', style: TextStyle(fontSize: 11, color: cs.outline)),
                              ],
                            ),
                          ),
                          ...groupSales.map((s) => _SaleTile(sale: s, isDark: isDark, cs: cs, cur: cur, db: _db, theme: theme)),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: const AnimatedBottomNav(currentIndex: 2),
    );
  }
}

class _SaleTile extends StatelessWidget {
  final Sale sale;
  final bool isDark;
  final ColorScheme cs;
  final String cur;
  final DatabaseService db;
  final ThemeData theme;
  const _SaleTile({required this.sale, required this.isDark, required this.cs, required this.cur, required this.db, required this.theme});

  Color get _methodColor {
    switch (sale.paymentMethod) {
      case 'Card': return AppColors.indigo500;
      case 'Wallet': return AppColors.violet500;
      default: return AppColors.emerald500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Container(width: 3, height: 52, decoration: BoxDecoration(color: _methodColor, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Sale #${sale.id}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: _methodColor.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(sale.paymentMethod, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _methodColor)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${sale.items.length} items • ${DateFormat.jm().format(sale.dateTime)}',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$cur${sale.total.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _methodColor)),
                const SizedBox(height: 3),
                const Text('Paid', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.emerald500)),
              ],
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: cs.outline),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.lightBorder, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Row(children: [
              Icon(Icons.receipt_long_rounded, color: _methodColor),
              const SizedBox(width: 10),
              Text('Sale #${sale.id}', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 4),
            Text('${DateFormat.yMMMd().add_jm().format(sale.dateTime)} • ${sale.paymentMethod}', style: theme.textTheme.bodyMedium),
            const Divider(height: 28),
            ...sale.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${item.product.name} × ${item.quantity}'),
                Text('$cur${item.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            )),
            const Divider(height: 20),
            _row('Subtotal', '$cur${sale.subtotal.toStringAsFixed(2)}'),
            if (sale.discount > 0) _row('Discount', '-$cur${sale.discount.toStringAsFixed(2)}', color: AppColors.red500),
            _row('Tax', '$cur${sale.tax.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _row('Total Paid', '$cur${sale.total.toStringAsFixed(2)}', bold: true, color: _methodColor),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: bold ? const TextStyle(fontWeight: FontWeight.w700, fontSize: 16) : null),
        Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 18 : 14, color: color)),
      ]),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _SummaryChip({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
    ]);
  }
}
