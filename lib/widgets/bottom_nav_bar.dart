// Redirects to AnimatedBottomNav — kept for backward compat.
export 'animated_bottom_nav.dart';
import 'animated_bottom_nav.dart';

/// Alias kept so old imports don't break during migration.
class CustomBottomNavBar extends AnimatedBottomNav {
  const CustomBottomNavBar({required super.currentIndex, super.key});
}
