import 'package:flutter/material.dart';
import '../theme.dart';

enum StockStatus { inStock, lowStock, outOfStock }

class StockBadge extends StatelessWidget {
  final int quantity;
  final int threshold;

  const StockBadge({super.key, required this.quantity, required this.threshold});

  StockStatus get _status {
    if (quantity == 0) return StockStatus.outOfStock;
    if (quantity <= threshold) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    switch (_status) {
      case StockStatus.inStock:
        return _Badge(
          label: '$quantity in stock',
          textColor: isDark ? AppColors.emerald400 : AppColors.emerald600,
          bgColor: isDark ? AppColors.emerald600.withOpacity(0.15) : AppColors.emerald50,
          icon: Icons.check_circle_outline_rounded,
        );
      case StockStatus.lowStock:
        return _Badge(
          label: 'Low: $quantity left',
          textColor: isDark ? AppColors.amber400 : AppColors.amber500,
          bgColor: isDark ? AppColors.amber500.withOpacity(0.15) : AppColors.amber50,
          icon: Icons.warning_amber_rounded,
        );
      case StockStatus.outOfStock:
        return _Badge(
          label: 'Out of stock',
          textColor: isDark ? AppColors.red400 : AppColors.red500,
          bgColor: isDark ? AppColors.red500.withOpacity(0.15) : AppColors.red50,
          icon: Icons.remove_circle_outline_rounded,
        );
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color bgColor;
  final IconData icon;

  const _Badge({required this.label, required this.textColor, required this.bgColor, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
        ],
      ),
    );
  }
}
