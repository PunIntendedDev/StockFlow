import 'package:flutter/material.dart';

/// Breakpoints and helpers for adaptive layouts across mobile, tablet, and desktop.
class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 900;
  static const double wide = 1200;

  static const double contentMaxWidth = 960;
  static const double navMaxWidth = 420;
}

class ResponsiveLayout {
  ResponsiveLayout._();

  static double widthOf(BuildContext context) => MediaQuery.sizeOf(context).width;

  static bool isMobile(BuildContext context) => widthOf(context) < AppBreakpoints.tablet;

  static bool isTablet(BuildContext context) {
    final w = widthOf(context);
    return w >= AppBreakpoints.tablet && w < AppBreakpoints.desktop;
  }

  static bool isDesktop(BuildContext context) => widthOf(context) >= AppBreakpoints.desktop;

  /// Grid columns: 2 on phone, 3 on tablet, 4 on desktop.
  static int gridColumns(BuildContext context, {int mobile = 2, int tablet = 3, int desktop = 4}) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  /// Stat cards need taller cells on mobile to avoid overflow.
  static double statCardAspectRatio(BuildContext context) {
    if (isDesktop(context)) return 1.85;
    if (isTablet(context)) return 1.65;
    return 1.35;
  }

  /// Quick actions: wider/shorter on desktop, taller on mobile.
  static double quickActionAspectRatio(BuildContext context) {
    if (isDesktop(context)) return 2.8;
    if (isTablet(context)) return 2.4;
    return 2.0;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    if (isDesktop(context)) return const EdgeInsets.symmetric(horizontal: 32);
    if (isTablet(context)) return const EdgeInsets.symmetric(horizontal: 24);
    return const EdgeInsets.symmetric(horizontal: 16);
  }
}

/// Centers content and caps width on large screens.
/// Uses heightFactor so Align shrink-wraps in unbounded sliver/viewport height.
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth ?? AppBreakpoints.contentMaxWidth),
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      ),
    );
  }
}

/// Wraps a bottom nav bar so it doesn't stretch across desktop viewports.
/// Must shrink-wrap height — bare Align expands to full scaffold height.
class ResponsiveNavBar extends StatelessWidget {
  final Widget child;

  const ResponsiveNavBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppBreakpoints.navMaxWidth),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
