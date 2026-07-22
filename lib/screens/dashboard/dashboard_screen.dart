// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/sale.dart';
import '../../services/database_service.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/action_button.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../widgets/section_header.dart';
import '../../widgets/responsive_layout.dart';
import '../../theme.dart';
import '../../routes.dart';
import '../../providers/theme_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _db = DatabaseService();
  bool _lowStockBannerDismissed = false;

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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return 'S';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final recentSales = _db.getSales().take(4).toList();
    final cur = _db.currencySymbol;
    final columns = ResponsiveLayout.gridColumns(context);
    final pagePad = ResponsiveLayout.pagePadding(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.scaffoldGradient(isDark)),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ResponsiveContent(
                  padding: pagePad,
                  child: _buildHeader(theme, cs, isDark, themeProvider),
                ),
              ),
              SliverPadding(
                padding: pagePad,
                sliver: SliverToBoxAdapter(
                  child: ResponsiveContent(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return GridView.count(
                              crossAxisCount: columns,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: ResponsiveLayout.statCardAspectRatio(context),
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              children: [
                                StatCard(
                                  title: 'Total Products',
                                  value: '${_db.totalProductsCount}',
                                  icon: Icons.inventory_2_rounded,
                                  accentColor: AppColors.teal500,
                                  isPositive: true,
                                ),
                                StatCard(
                                  title: 'Low Stock',
                                  value: '${_db.lowStockProductsCount}',
                                  icon: Icons.warning_amber_rounded,
                                  accentColor: AppColors.gold500,
                                  isPositive: _db.lowStockProductsCount == 0,
                                  subtitle: _db.lowStockProductsCount > 0 ? 'Needs attention' : 'All clear',
                                ),
                                StatCard(
                                  title: "Today's Sales",
                                  value: '$cur${_db.todaySalesRevenue.toStringAsFixed(2)}',
                                  icon: Icons.payments_rounded,
                                  accentColor: AppColors.teal600,
                                  isPositive: true,
                                ),
                                StatCard(
                                  title: 'Monthly Revenue',
                                  value: '$cur${_db.monthlySalesRevenue.toStringAsFixed(2)}',
                                  icon: Icons.insights_rounded,
                                  accentColor: AppColors.violet500,
                                  isPositive: true,
                                ),
                              ],
                            );
                          },
                        ),

                        if (_db.lowStockProductsCount > 0 && !_lowStockBannerDismissed) ...[
                          const SizedBox(height: 16),
                          _LowStockBanner(
                            count: _db.lowStockProductsCount,
                            isDark: isDark,
                            onDismiss: () => setState(() => _lowStockBannerDismissed = true),
                            onView: () => Navigator.pushNamed(context, AppRoutes.notifications),
                          ),
                        ],

                        const SizedBox(height: 24),
                        const SectionHeader(title: 'Quick Actions', subtitle: 'Jump to common tasks'),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final actionCols = ResponsiveLayout.isDesktop(context) ? 4 : 2;
                            return GridView.count(
                              crossAxisCount: actionCols,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: ResponsiveLayout.quickActionAspectRatio(context),
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              children: [
                                QuickActionButton(label: 'New Sale', icon: Icons.point_of_sale_rounded, color: AppColors.teal500, onTap: () => Navigator.pushNamed(context, AppRoutes.newSale)),
                                QuickActionButton(label: 'Add Product', icon: Icons.add_box_rounded, color: AppColors.violet500, onTap: () => Navigator.pushNamed(context, AppRoutes.addEditProduct)),
                                QuickActionButton(label: 'Reports', icon: Icons.bar_chart_rounded, color: AppColors.teal600, onTap: () => Navigator.pushNamed(context, AppRoutes.reports)),
                                QuickActionButton(label: 'Categories', icon: Icons.category_rounded, color: AppColors.gold500, onTap: () => Navigator.pushNamed(context, AppRoutes.categories)),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 24),
                        SectionHeader(title: 'Recent Transactions', actionLabel: 'See All', onAction: () => Navigator.pushNamed(context, AppRoutes.salesHistory)),
                        const SizedBox(height: 12),

                        if (recentSales.isEmpty)
                          _EmptyActivity(isDark: isDark, cs: cs)
                        else
                          ...recentSales.map((s) => _SaleTile(sale: s, isDark: isDark, cs: cs, cur: cur, onTap: () => _showSaleDialog(s))),

                        SizedBox(height: MediaQuery.paddingOf(context).bottom + 88),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AnimatedBottomNav(currentIndex: 0),
    );
  }

  Widget _buildHeader(ThemeData theme, ColorScheme cs, bool isDark, ThemeProvider tp) {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: AppTheme.primaryGlow(cs.primary),
                    border: Border.all(color: Colors.white.withOpacity(0.25), width: 2),
                  ),
                  child: Center(
                    child: Text(
                      _initials(_db.ownerName),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      _db.ownerName.isNotEmpty ? _db.ownerName : 'Shop Owner',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _HeaderIconButton(
                icon: tp.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                onPressed: tp.toggleTheme,
                tooltip: 'Toggle theme',
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _HeaderIconButton(
                    icon: Icons.notifications_outlined,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                  if (_db.lowStockProductsCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppColors.coral500,
                          shape: BoxShape.circle,
                          border: Border.all(color: isDark ? AppColors.darkBg : Colors.white, width: 1.5),
                          boxShadow: [BoxShadow(color: AppColors.coral500.withOpacity(0.5), blurRadius: 4)],
                        ),
                      ),
                    ),
                ],
              ),
              _HeaderIconButton(
                icon: Icons.settings_outlined,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cs.primary.withOpacity(isDark ? 0.18 : 0.10),
                  cs.primary.withOpacity(isDark ? 0.08 : 0.04),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.primary.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.storefront_rounded, size: 15, color: cs.primary),
                const SizedBox(width: 6),
                Text(
                  _db.shopName.isNotEmpty ? _db.shopName : 'My Shop',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSaleDialog(Sale sale) {
    final cur = _db.currencySymbol;
    final dateStr = DateFormat.yMMMd().add_jm().format(sale.dateTime);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppTheme.floatingShadow,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          builder: (_, ctrl) => ListView(
            controller: ctrl,
            padding: const EdgeInsets.all(24),
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Invoice #${sale.id}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              Text('$dateStr • ${sale.paymentMethod}', style: Theme.of(context).textTheme.bodyMedium),
              const Divider(height: 28),
              ...sale.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${item.product.name} × ${item.quantity}', style: Theme.of(context).textTheme.bodyLarge)),
                    Text('$cur${item.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              )),
              const Divider(height: 24),
              _totalRow('Subtotal', '$cur${sale.subtotal.toStringAsFixed(2)}'),
              if (sale.discount > 0) _totalRow('Discount', '-$cur${sale.discount.toStringAsFixed(2)}', color: AppColors.coral500),
              _totalRow('Tax (${(_db.taxRate * 100).toStringAsFixed(0)}%)', '$cur${sale.tax.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _totalRow('Total Paid', '$cur${sale.total.toStringAsFixed(2)}', bold: true, color: AppColors.teal600),
            ],
          ),
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: bold ? const TextStyle(fontWeight: FontWeight.w700, fontSize: 16) : null),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 18 : 14, color: color)),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  const _HeaderIconButton({required this.icon, required this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          boxShadow: isDark ? null : AppTheme.inputShadow,
        ),
        child: Icon(icon, size: 18),
      ),
      onPressed: onPressed,
      tooltip: tooltip,
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  final int count;
  final bool isDark;
  final VoidCallback onDismiss;
  final VoidCallback onView;
  const _LowStockBanner({required this.count, required this.isDark, required this.onDismiss, required this.onView});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.gold600.withOpacity(0.18), AppColors.gold600.withOpacity(0.08)]
              : [AppColors.gold50, Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold500.withOpacity(0.35)),
        boxShadow: AppTheme.cardShadowColored(AppColors.gold500),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.gold500.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.warning_amber_rounded, color: AppColors.gold600, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count product${count > 1 ? 's are' : ' is'} running low on stock.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.gold400 : const Color(0xFF92400E),
              ),
            ),
          ),
          TextButton(
            onPressed: onView,
            style: TextButton.styleFrom(foregroundColor: AppColors.gold600, minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: const Text('View', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, size: 16, color: isDark ? AppColors.gold400 : AppColors.gold600),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  final bool isDark;
  final ColorScheme cs;
  const _EmptyActivity({required this.isDark, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppTheme.cardSurfaceGradient(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.point_of_sale_outlined, size: 32, color: cs.primary),
          ),
          const SizedBox(height: 12),
          Text('No transactions yet', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 4),
          Text('Start a sale to see activity here.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  final Sale sale;
  final bool isDark;
  final ColorScheme cs;
  final String cur;
  final VoidCallback onTap;
  const _SaleTile({required this.sale, required this.isDark, required this.cs, required this.cur, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = sale.paymentMethod == 'Card'
        ? AppColors.violet500
        : sale.paymentMethod == 'Wallet'
            ? AppColors.teal600
            : AppColors.teal500;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppTheme.cardSurfaceGradient(isDark),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 44,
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('#${sale.id}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('${sale.items.length} items • ${sale.paymentMethod}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$cur${sale.total.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: color)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.teal500.withOpacity(0.15), AppColors.teal500.withOpacity(0.08)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.teal500.withOpacity(0.2)),
                  ),
                  child: Text(
                    'Paid',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.teal400 : AppColors.teal600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
