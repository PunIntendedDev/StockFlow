import 'package:flutter/material.dart';
import '../theme.dart';

/// Premium card with layered depth and gradient surface.
class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Color? accentColor;

  const CustomCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
    this.borderRadius,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final br = borderRadius ?? BorderRadius.circular(18);
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;

    final container = Container(
      decoration: BoxDecoration(
        gradient: color != null
            ? null
            : AppTheme.cardSurfaceGradient(isDark),
        color: color,
        borderRadius: br,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: AppTheme.cardShadowColored(accent),
      ),
      child: ClipRRect(
        borderRadius: br,
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: br,
          child: container,
        ),
      );
    }
    return container;
  }
}
