
import 'package:flutter/material.dart';
import '../../seller/services/seller_service.dart';
import '../../services/auth_service.dart';
import '../services/seller_dashboard_service.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() =>
      _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color backgroundColor = Color(0xFFFBF9FE);
  static const Color mutedText = Color(0xFF81758F);
  static const Color borderColor = Color(0xFFDCC5F2);

  Map<String, dynamic>? application;
  bool isLoading = true;

  Map<String, dynamic> analytics = {};
  bool analyticsLoading = true;
  String? analyticsError;

  @override
  void initState() {
    super.initState();
    loadSellerData();
    loadAnalytics();
  }

  Future<void> loadSellerData() async {
    try {
      final data = await SellerService.getMyApplication();

      if (!mounted) return;

      setState(() {
        application = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadAnalytics() async {
    setState(() {
      analyticsLoading = true;
      analyticsError = null;
    });

    try {
      final result = await SellerDashboardService.getAnalytics();

      if (!mounted) return;

      setState(() {
        analytics = result;
        analyticsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        analyticsError = e.toString();
        analyticsLoading = false;
      });
    }
  }

  Future<void> refreshDashboard() async {
    await Future.wait([
      loadSellerData(),
      loadAnalytics(),
    ]);
  }

  String analyticsValue(String key) {
    if (analyticsLoading) return '...';
    if (analyticsError != null) return '--';
    return '${analytics[key] ?? 0}';
  }

  Future<void> logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/getStarted',
          (route) => false,
    );
  }

  Widget sectionHeading(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: darkPurple,
            letterSpacing: -0.5,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: mutedText,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor.withOpacity(0.65)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.10),
            blurRadius: 17,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -22,
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.055),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 4,
              color: color,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 11, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withOpacity(0.20),
                            color.withOpacity(0.07),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: color, size: 22),
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      color: darkPurple,
                      letterSpacing: -0.9,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget inventoryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.22)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const Spacer(),
              Icon(
                Icons.circle,
                size: 9,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 13),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: -0.7,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: mutedText,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
    required String number,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.075),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                Container(
                  height: 58,
                  width: 58,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withOpacity(0.20),
                        color.withOpacity(0.07),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        right: 7,
                        top: 6,
                        child: Text(
                          number,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: color.withOpacity(0.5),
                          ),
                        ),
                      ),
                      Icon(icon, size: 28, color: color),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: darkPurple,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: mutedText,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color: lavender,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: primaryPurple,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget welcomeHeader(String businessName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF54218B),
            Color(0xFF7C3DB5),
            Color(0xFFA66BD3),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.23),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -18,
            child: Icon(
              Icons.storefront_rounded,
              size: 115,
              color: Colors.white.withOpacity(0.09),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.17),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.22),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.waving_hand_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Welcome back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Your Store',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                businessName.toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.17),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: Color(0xFFB9F6CA),
                      size: 17,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Seller Account • Approved',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final businessName =
        application?['business_name'] ?? 'Your Business';

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 390;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkPurple,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BASKLET',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: darkPurple,
              ),
            ),
            Text(
              'SELLER DASHBOARD',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: mutedText,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: refreshDashboard,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 7),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryPurple,
        ),
      )
          : RefreshIndicator(
        color: primaryPurple,
        onRefresh: refreshDashboard,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
          children: [
            welcomeHeader(businessName.toString()),

            const SizedBox(height: 28),

            sectionHeading(
              'Business Overview',
              subtitle: 'A quick look at your store performance',
            ),

            const SizedBox(height: 17),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isSmallScreen ? 0.88 : 1.17,
              children: [
                statCard(
                  title: 'Products',
                  value: analyticsValue('total_products'),
                  icon: Icons.inventory_2_rounded,
                  color: const Color(0xFF8B50C1),
                  label: 'CATALOG',
                ),
                statCard(
                  title: 'Orders',
                  value: analyticsValue('total_orders'),
                  icon: Icons.shopping_bag_rounded,
                  color: const Color(0xFF4388CA),
                  label: 'SALES',
                ),
                statCard(
                  title: 'Pending Orders',
                  value: analyticsValue('pending_orders'),
                  icon: Icons.pending_actions_rounded,
                  color: const Color(0xFFE39A36),
                  label: 'ACTION',
                ),
                statCard(
                  title: 'Revenue',
                  value: 'Rs. ${analyticsValue('total_sales')}',
                  icon: Icons.account_balance_wallet_rounded,
                  color: const Color(0xFF329B70),
                  label: 'EARNINGS',
                ),
              ],
            ),

            const SizedBox(height: 30),

            sectionHeading(
              'Inventory Summary',
              subtitle: 'Keep track of your product availability',
            ),

            const SizedBox(height: 17),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isSmallScreen ? 0.72 : 1.05,
              children: [
                inventoryCard(
                  title: 'Active Products',
                  value: analyticsValue('active_products'),
                  icon: Icons.check_circle_rounded,
                  color: const Color(0xFF329B70),
                  description: 'Products available',
                ),
                inventoryCard(
                  title: 'Low Stock',
                  value: analyticsValue('low_stock_products'),
                  icon: Icons.warning_amber_rounded,
                  color: const Color(0xFFE39A36),
                  description: 'Need restocking',
                ),
                inventoryCard(
                  title: 'Out of Stock',
                  value: analyticsValue('out_of_stock_products'),
                  icon: Icons.remove_shopping_cart_rounded,
                  color: const Color(0xFFD95368),
                  description: 'Currently unavailable',
                ),
              ],
            ),

            const SizedBox(height: 30),

            sectionHeading(
              'Manage Your Store',
              subtitle: 'Your store tools, all in one place',
            ),

            const SizedBox(height: 17),

            actionCard(
              title: 'My Products',
              description: 'Add, edit and manage your products',
              icon: Icons.inventory_2_rounded,
              color: const Color(0xFF8B50C1),
              number: '01',
              onTap: () {
                Navigator.pushNamed(context, '/seller/products');
              },
            ),

            actionCard(
              title: 'My Orders',
              description: 'View and manage customer orders',
              icon: Icons.shopping_bag_rounded,
              color: const Color(0xFF4388CA),
              number: '02',
              onTap: () {
                Navigator.pushNamed(context, '/seller/orders');
              },
            ),

            actionCard(
              title: 'Inventory',
              description: 'Manage product stock and availability',
              icon: Icons.warehouse_rounded,
              color: const Color(0xFFE39A36),
              number: '03',
              onTap: () {
                Navigator.pushNamed(context, '/seller/inventory');
              },
            ),

            actionCard(
              title: 'Business Profile',
              description: 'View your business application details',
              icon: Icons.storefront_rounded,
              color: const Color(0xFF329B70),
              number: '04',
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/seller/business-profile',
                );
              },
            ),

            const SizedBox(height: 12),

            Center(
              child: Text(
                'BASKLET • Seller Centre',
                style: TextStyle(
                  fontSize: 11,
                  color: mutedText.withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
