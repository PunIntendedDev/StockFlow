import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/inventory/inventory_list_screen.dart';
import 'screens/inventory/add_edit_product_screen.dart';
import 'screens/inventory/product_details_screen.dart';
import 'screens/inventory/categories_screen.dart';
import 'screens/sales/new_sale_screen.dart';
import 'screens/sales/sales_history_screen.dart';
import 'screens/reports/reports_dashboard_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/settings/settings_screen.dart';

class AppRoutes {
  static const String login         = '/login';
  static const String register      = '/register';
  static const String forgotPassword= '/forgot-password';
  static const String dashboard     = '/dashboard';
  static const String inventoryList = '/inventory-list';
  static const String addEditProduct= '/add-edit-product';
  static const String productDetails= '/product-details';
  static const String categories    = '/categories';
  static const String newSale       = '/new-sale';
  static const String salesHistory  = '/sales-history';
  static const String reports       = '/reports';
  static const String notifications = '/notifications';
  static const String profile       = '/profile';
  static const String settings      = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    login:          (context) => const LoginScreen(),
    register:       (context) => const RegisterScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    dashboard:      (context) => const DashboardScreen(),
    inventoryList:  (context) => const InventoryListScreen(),
    addEditProduct: (context) => const AddEditProductScreen(),
    productDetails: (context) => const ProductDetailsScreen(),
    categories:     (context) => const CategoriesScreen(),
    newSale:        (context) => const NewSaleScreen(),
    salesHistory:   (context) => const SalesHistoryScreen(),
    reports:        (context) => const ReportsDashboardScreen(),
    notifications:  (context) => const NotificationsScreen(),
    profile:        (context) => const ProfileScreen(),
    settings:       (context) => const SettingsScreen(),
  };
}
