
import 'package:flutter/material.dart';

import 'admin/screens/admin_login_screen.dart';
import 'admin/screens/reset_password_screen.dart';
import 'admin/screens/admin_dashboard_screen.dart';
import 'admin/screens/admin_customers_screen.dart';
import 'admin/screens/admin_products_screen.dart';
import 'admin/screens/admin_categories_screen.dart';
import 'admin/screens/admin_orders_screen.dart';
import 'admin/screens/admin_payments_screen.dart';
import 'admin/screens/admin_sellers_screen.dart';
import 'admin/screens/admin_banner_screen.dart';

void main() {
  runApp(AdminApp());
}

class AdminApp extends StatelessWidget {
  AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final token = Uri.base.queryParameters['token'];

    return MaterialApp(
      title: 'Basklet Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
      ),

      // Open Reset Password when a token exists in the URL.
      home: token != null && token.isNotEmpty
          ? ResetPasswordScreen(token: token)
          : AdminLoginScreen(),

      routes: {
        '/admin/login': (context) => AdminLoginScreen(),
        '/admin/dashboard': (context) => AdminDashboardScreen(),
        '/admin/customers': (context) => AdminCustomersScreen(),
        '/admin/products': (context) => AdminProductsScreen(),
        '/admin/active-products': (context) => AdminProductsScreen(
          initialFilter: 'active',
        ),
        '/admin/categories': (context) => AdminCategoriesScreen(),
        '/admin/orders': (context) => AdminOrdersScreen(),
        '/admin/pending-orders': (context) => AdminOrdersScreen(
          initialFilter: 'Pending',
        ),
        '/admin/payments': (context) => AdminPaymentsScreen(),
        '/admin/sellers': (context) => AdminSellersScreen(),
        '/admin/banners': (context) => AdminBannerScreen(),
      },
    );
  }
}
