// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/database_service.dart';
import '../../providers/theme_provider.dart';
import '../../theme.dart';
import '../../routes.dart';
import '../../widgets/app_dropdown.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _db = DatabaseService();
  late String _currency;
  late TextEditingController _taxCtrl;
  bool _isSaving = false;

  final List<Map<String, String>> _currencies = const [
    {'symbol': r'$', 'name': r'USD ($)'},
    {'symbol': r'€', 'name': r'EUR (€)'},
    {'symbol': r'£', 'name': r'GBP (£)'},
    {'symbol': r'Rs', 'name': r'PKR (Rs)'},
    {'symbol': r'₹', 'name': r'INR (₹)'},
    {'symbol': r'C$', 'name': r'CAD (C$)'},
    {'symbol': r'A$', 'name': r'AUD (A$)'},
  ];

  @override
  void initState() {
    super.initState();
    _currency = _db.currencySymbol;
    _taxCtrl = TextEditingController(text: (_db.taxRate * 100).toStringAsFixed(1));
    _db.addListener(_onDbChange);
  }

  @override
  void dispose() {
    _db.removeListener(_onDbChange);
    _taxCtrl.dispose();
    super.dispose();
  }

  void _onDbChange() {
    if (mounted && !_isSaving) {
      setState(() {
        _currency = _db.currencySymbol;
        _taxCtrl.text = (_db.taxRate * 100).toStringAsFixed(1);
      });
    }
  }

  Future<void> _saveSettings() async {
    final taxPct = double.tryParse(_taxCtrl.text) ?? 8.0;
    final taxRate = taxPct / 100.0;
    setState(() => _isSaving = true);
    try {
      await _db.updateShopSettings(
        currencySymbol: _currency,
        taxRate: taxRate,
      );
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings saved successfully!'),
            backgroundColor: AppColors.emerald500,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving settings: $e'),
            backgroundColor: AppColors.red500,
          ),
        );
      }
    }
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of your account?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red500),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Theme Section
          _sectionTitle('Appearance', theme),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: SwitchListTile(
              value: themeProvider.isDarkMode,
              onChanged: (val) => themeProvider.setDarkMode(val),
              title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                themeProvider.isDarkMode ? 'Dark obsidian palette enabled' : 'Light soft palette enabled',
                style: const TextStyle(fontSize: 12),
              ),
              secondary: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: cs.primary,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 24),

          // Financial Settings (Currency & Tax)
          _sectionTitle('Store & Finance Settings', theme),
          const SizedBox(height: 10),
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
                AppDropdown<String>(
                  value: _currency,
                  label: 'Store Currency Symbol',
                  prefixIcon: Icons.monetization_on_outlined,
                  items: _currencies.map((c) => AppDropdownItem(
                    value: c['symbol']!,
                    label: c['name']!,
                    icon: Icons.payments_outlined,
                  )).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _currency = val);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _taxCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Sales Tax Rate (%)',
                    prefixIcon: Icon(Icons.percent_rounded),
                    suffixText: '%',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveSettings,
                    icon: _isSaving
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.save_rounded, size: 18),
                    label: const Text('Save Financial Settings'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Account & System
          _sectionTitle('Account & App', theme),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person_outline_rounded, color: cs.primary),
                  title: const Text('Edit Shop Profile', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.indigo500),
                  title: const Text('About StockFlow', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Version 1.0.0 • Firebase Connected', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showAboutDialog,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.red500),
                  title: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.red500)),
                  onTap: _signOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const String _repoUrl = 'https://github.com/PunIntendedDev/StockFlow';

  void _showAboutDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppTheme.floatingShadow,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.5,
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
                      color: Theme.of(ctx).colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text('StockFlow', style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 6),
                Text('Version 1.0.0 • Firebase Connected', style: Theme.of(ctx).textTheme.bodyMedium),
                const Divider(height: 28),
                Text(
                  'A simple inventory and sales management app for small businesses, '
                  'built with Flutter and Firebase.',
                  style: Theme.of(ctx).textTheme.bodyLarge,
                ),
                const Divider(height: 24),
                _totalRow('Version', '1.0.0'),
                _totalRow('Backend', 'Firebase'),
                const SizedBox(height: 8),
                Text('Repository', style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () async {
                    await Clipboard.setData(const ClipboardData(text: _repoUrl));
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('Repository link copied')),
                      );
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBg : AppColors.lightBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _repoUrl,
                            style: const TextStyle(fontSize: 12.5, color: AppColors.indigo500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy_rounded, size: 16, color: AppColors.indigo500),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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

  Widget _sectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}