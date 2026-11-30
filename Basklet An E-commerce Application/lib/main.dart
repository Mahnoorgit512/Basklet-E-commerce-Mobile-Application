import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/get_started.dart';
import 'screens/login_screen.dart';
import 'screens/sign_up screen.dart';
import 'screens/home_screen.dart';
import 'screens/addresses_screen.dart';
import 'admin/screens/admin_login_screen.dart';
import 'admin/screens/admin_dashboard_screen.dart';
import 'screens/account_type_screen.dart';
import 'seller/screens/seller_dashboard_screen.dart';
import 'seller/screens/seller_products_screen.dart';
import 'seller/screens/seller_orders_screen.dart';
import 'seller/screens/seller_inventory_screen.dart';
import 'seller/screens/seller_business_profile_screen.dart';
import 'seller/screens/seller_application_screen.dart';
import 'seller/screens/seller_application_status_screen.dart';
import 'screens/forgot_password_screen.dart';

void main(){
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BaskletApp());
}

class BaskletApp extends StatelessWidget {
  const BaskletApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:SplashScreen(),
      routes: {
        '/getStarted': (context) => getStarted(),
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),
        '/home': (context) => HomeScreen(),
        '/addresses': (context) => AddressesScreen(),
        '/admin/login': (context) => AdminLoginScreen(),
        '/admin/dashboard': (context) => AdminDashboardScreen(),
        '/account-type': (context) => AccountTypeScreen(),
        '/seller/dashboard': (context) => SellerDashboardScreen(),
        '/seller/products': (context) => SellerProductsScreen(),
        '/seller/orders': (context) => SellerOrdersScreen(),
        '/seller/inventory': (context) => SellerInventoryScreen(),
        '/seller/business-profile': (context) => SellerBusinessProfileScreen(),
        '/seller/application': (context) => SellerApplicationScreen(),
        '/seller/application-status': (context) => SellerApplicationStatusScreen(),
        '/forgot-password': (context) => ForgotPasswordScreen(
          accountType:
          (ModalRoute.of(context)?.settings.arguments as String?) ?? 'buyer',
        ),
      },
    );
  }
}
