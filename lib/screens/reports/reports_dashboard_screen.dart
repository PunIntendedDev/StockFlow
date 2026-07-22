import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/sale.dart';
import '../../services/database_service.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../theme.dart';

class ReportsDashboardScreen extends StatefulWidget {
  const ReportsDashboardScreen({super.key});

  @override
  State<ReportsDashboardScreen> createState() => _ReportsDashboardScreenState();
}

class _ReportsDashboardScreenState extends State<ReportsDashboardScreen> {
  final _db = DatabaseService();
  String _timeline = 'Week';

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

  List<Sale> _getSalesForTimeline() {
    final now = DateTime.now();
    final sales = _db.getSales();
    DateTime from;
    switch (_timeline) {
      case 'Today': from = DateTime(now.year, now.month, now.day); break;
      case 'Month': from = DateTime(now.year, now.month, 1); break;
      case 'Year': from = DateTime(now.year, 1, 1); break;
      default: from = now.subtract(Duration(days: now.weekday - 1)).subtract(Duration(hours: now.hour, minutes: now.minute)); // Week
    }
    return sales.where((s) => s.dateTime.isAfter(from)).toList();
  }

  /// Returns label → total revenue for chart bars
  Map<String, double> _getChartData(List<Sale> sales) {
    if (_timeline == 'Today') {
      final hours = {for (var h in [9, 11, 13, 15, 17, 19]) '$h:00': 0.0};
      for (final s in sales) {
        final bucket = '${(s.dateTime.hour ~/ 2) * 2}:00';
        if (hours.containsKey(bucket)) hours[bucket] = (hours[bucket] ?? 0) + s.total;
      }
      return hours;
    } else if (_timeline == 'Week') {
      final days = {for (var d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) d: 0.0};
      const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      for (final s in sales) {
        final label = labels[s.dateTime.weekday - 1];
        days[label] = (days[label] ?? 0) + s.total;
      }
      return days;
    } else if (_timeline == 'Month') {
      final weeks = {'Wk 1': 0.0, 'Wk 2': 0.0, 'Wk 3': 0.0, 'Wk 4': 0.0};
      for (final s in sales) {
        final wk = 'Wk ${((s.dateTime.day - 1) ~/ 7) + 1}';
        if (weeks.containsKey(wk)) weeks[wk] = (weeks[wk] ?? 0) + s.total;
      }
      return weeks;
    } else {
      final months = {for (var m in ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']) m: 0.0};
      const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      for (final s in sales) {
        months[labels[s.dateTime.month - 1]] = (months[labels[s.dateTime.month - 1]] ?? 0) + s.total;
      }
      return months;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final sales = _getSalesForTimeline();
    final cur = _db.currencySymbol;

    final revenue = sales.fold(0.0, (s, e) => s + e.total);
    final profit = sales.fold(0.0, (s, e) => s + e.items.fold(0.0, (ps, item) => ps + item.product.profitMargin * item.quantity));
    final avgTicket = sales.isEmpty ? 0.0 : revenue / sales.length;
    final chartData = _getChartData(sales);
    final maxBar = chartData.values.isEmpty ? 1.0 : (chartData.values.reduce(math.max) == 0 ? 1.0 : chartData.values.reduce(math.max));

    // Top products
    final qtyMap = <String, int>{};
    for (final s in sales) {
      for (final item in s.items) {
        qtyMap[item.product.id] = (qtyMap[item.product.id] ?? 0) + item.quantity;
      }
    }
    final topProducts = qtyMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final topList = topProducts.take(5).map((e) {
      final p = _db.getProductById(e.key);
      return p != null ? {'product': p, 'qty': e.value} : null;
    }).whereType<Map<String, dynamic>>().toList();

    final categories = _db.getCategories();
    final totalCatVal = categories.fold(0.0, (s, c) => s + c.valuation);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          // Timeline selector
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
              segments: ['Today', 'Week', 'Month', 'Year'].map((t) => ButtonSegment(value: t, label: Text(t, style: const TextStyle(fontSize: 12)))).toList(),
              selected: {_timeline},
              onSelectionChanged: (s) => setState(() => _timeline = s.first),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          // Hero metrics
          Row(children: [
            Expanded(child: _MetricCard(title: 'Revenue', value: '$cur${revenue.toStringAsFixed(2)}', icon: Icons.monetization_on_rounded, color: cs.primary, isDark: isDark)),
            const SizedBox(width: 12),
            Expanded(child: _MetricCard(title: 'Net Profit', value: '$cur${profit.toStringAsFixed(2)}', icon: Icons.trending_up_rounded, color: AppColors.emerald500, isDark: isDark)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _MetricCard(title: 'Avg. Ticket', value: '$cur${avgTicket.toStringAsFixed(2)}', icon: Icons.receipt_outlined, color: AppColors.violet500, isDark: isDark)),
            const SizedBox(width: 12),
            Expanded(child: _MetricCard(title: 'Transactions', value: '${sales.length}', icon: Icons.point_of_sale_rounded, color: AppColors.amber500, isDark: isDark)),
          ]),

          const SizedBox(height: 24),
          // Bar chart
          Text('Revenue Breakdown — $_timeline', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: chartData.entries.map((e) {
                      final fraction = e.value / maxBar;
                      final isMax = e.value == maxBar && e.value > 0;
                      return _Bar(label: e.key, fraction: fraction.clamp(0.05, 1.0), isMax: isMax, cs: cs, cur: cur, value: e.value);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          // Profit margin arc
          if (revenue > 0) ...[
            Text('Profit Margin', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 100, height: 80,
                    child: CustomPaint(
                      painter: _ArcPainter(ratio: (revenue > 0 ? profit / revenue : 0.0).toDouble().clamp(0.0, 1.0), color: cs.primary),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${(revenue > 0 ? (profit / revenue) * 100 : 0).toStringAsFixed(1)}%', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.primary)),
                      const Text('of revenue is profit', style: TextStyle(color: AppColors.lightTextSecondary, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Category breakdown
          if (categories.isNotEmpty) ...[
            Text('Stock by Category', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                children: categories.asMap().entries.map((e) {
                  final cat = e.value;
                  final fraction = totalCatVal > 0 ? cat.valuation / totalCatVal : 0.0;
                  final colors = [cs.primary, AppColors.violet500, AppColors.emerald500, AppColors.amber500, AppColors.red400];
                  final color = colors[e.key % colors.length];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            Text('${_db.currencySymbol}${cat.valuation.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: fraction.clamp(0.0, 1.0),
                            backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            valueColor: AlwaysStoppedAnimation(color),
                            minHeight: 7,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Top items
          if (topList.isNotEmpty) ...[
            Text('Top Performing Items', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                children: topList.asMap().entries.map((e) {
                  final rank = e.key + 1;
                  final item = e.value;
                  final rankColors = [AppColors.amber500, AppColors.lightTextSecondary, AppColors.amber400];
                  final rankColor = rank <= 3 ? rankColors[rank - 1] : cs.onSurfaceVariant;
                  return ListTile(
                    leading: Text('#$rank', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: rankColor)),
                    title: Text(item['product'].name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('SKU: ${item['product'].sku}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(8)),
                      child: Text('${item['qty']} sold', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.emerald600, fontSize: 13)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: const AnimatedBottomNav(currentIndex: 3),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _MetricCard({required this.title, required this.value, required this.icon, required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
                Text(title, style: const TextStyle(fontSize: 11, color: AppColors.lightTextSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final String label, cur;
  final double fraction, value;
  final bool isMax;
  final ColorScheme cs;
  const _Bar({required this.label, required this.fraction, required this.isMax, required this.cs, required this.cur, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (value > 0)
          Text('$cur${value.toStringAsFixed(0)}', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: isMax ? cs.primary : cs.onSurfaceVariant)),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 26,
          height: 120 * fraction,
          decoration: BoxDecoration(
            gradient: isMax ? AppTheme.primaryGradient : LinearGradient(
              colors: [cs.primary.withOpacity(0.4), cs.primary.withOpacity(0.25)],
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: isMax ? FontWeight.w700 : FontWeight.w500, color: isMax ? cs.primary : cs.onSurfaceVariant)),
      ],
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double ratio;
  final Color color;
  const _ArcPainter({required this.ratio, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.85;
    final r = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);

    // Background arc
    canvas.drawArc(rect, math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 12..color = color.withOpacity(0.12)..strokeCap = StrokeCap.round);
    // Filled arc
    if (ratio > 0) {
      canvas.drawArc(rect, math.pi, math.pi * ratio, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 12..color = color..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => oldDelegate.ratio != ratio || oldDelegate.color != color;
}
