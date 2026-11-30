
import 'package:flutter/material.dart';

import '../models/admin_dashboard_model.dart';
import '../services/admin_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AdminDashboardModel? dashboard;
  bool isLoading = true;
  String? errorMessage;

  static const Color primary = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color background = Color(0xFFFBF9FE);
  static const Color muted = Color(0xFF81758F);

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await AdminService.getDashboard();

      if (!mounted) return;

      setState(() {
        dashboard = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AdminService.logout();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/admin/login',
            (route) => false,
      );
    }
  }

  void openCustomers() {
    Navigator.pushNamed(context, '/admin/customers');
  }

  void showComingSoon(String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section management will be available soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: const Color(0xFFE6D8F2)),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.055),
                blurRadius: 17,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 145;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.11),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(icon, color: color, size: 22),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.north_east_rounded,
                        size: 17,
                        color: muted.withOpacity(0.7),
                      ),
                    ],
                  ),
                  if (!compact) const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            color: darkPurple,
                            letterSpacing: -0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: darkPurple,
        ),
      ),
    );
  }

  Widget buildWelcomeHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF8D50C4),
            Color(0xFF67329F),
            Color(0xFF54218B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.20),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -35,
            child: Icon(
              Icons.storefront_rounded,
              size: 150,
              color: Colors.white.withOpacity(0.075),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.20),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.dashboard_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'ADMIN CONTROL CENTER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Dashboard Overview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Manage and monitor your marketplace in one place.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.83),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 17),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF9EF0C0),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Marketplace dashboard',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // BANNER MANAGEMENT SHORTCUT
  Widget buildBannerManagementCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/admin/banners');
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE6D8F2)),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.045),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  color: primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Banner Management',
                      style: TextStyle(
                        color: darkPurple,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Upload, replace, activate and manage home screen banners.',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: primary,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildRecentOrders() {
    final orders = dashboard!.recentOrders;

    if (orders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE6D8F2)),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 34,
              color: primary,
            ),
            SizedBox(height: 10),
            Text(
              'No recent orders available.',
              style: TextStyle(color: muted),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6D8F2)),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: List.generate(orders.length, (index) {
          final order = orders[index];

          return Column(
            children: [
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/admin/orders');
                },
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(index == 0 ? 18 : 0),
                  bottom: Radius.circular(
                    index == orders.length - 1 ? 18 : 0,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFF0E5FF),
                              Color(0xFFE7D3FA),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          color: primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.orderNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: darkPurple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              order.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            order.total.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: darkPurple,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: lavender,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              order.status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: darkPurple,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 7),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: muted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (index != orders.length - 1)
                const Divider(
                  height: 1,
                  indent: 72,
                  endIndent: 16,
                  color: Color(0xFFF0EAF5),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load dashboard',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: loadDashboard,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF9255C8),
                    Color(0xFF67329F),
                  ],
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'BASKLET',
              style: TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w900,
                fontSize: 17,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: lavender,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'ADMIN',
                style: TextStyle(
                  color: darkPurple,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: loadDashboard,
            icon: const Icon(Icons.refresh_rounded, color: primary),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded, color: primary),
          ),
          const SizedBox(width: 10),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFF0EAF5),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: primary),
      )
          : errorMessage != null
          ? buildErrorState()
          : dashboard == null
          ? const Center(
        child: Text(
          'No dashboard data available',
          style: TextStyle(color: muted),
        ),
      )
          : RefreshIndicator(
        color: primary,
        onRefresh: loadDashboard,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final horizontalPadding = width >= 1200
                ? 32.0
                : width >= 700
                ? 24.0
                : 16.0;

            final columns = width >= 1200
                ? 4
                : width >= 800
                ? 4
                : width >= 550
                ? 3
                : 2;

            return SingleChildScrollView(
              physics:
              const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 23,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1400,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      buildWelcomeHeader(),
                      const SizedBox(height: 27),

                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 21,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius:
                              BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(width: 9),
                          const Expanded(
                            child: Text(
                              'Marketplace Statistics',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w800,
                                color: darkPurple,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.insights_rounded,
                            color: primary,
                            size: 19,
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: width >= 1100
                            ? 1.65
                            : width >= 550
                            ? 1.45
                            : 1.35,
                        children: [
                          statCard(
                            title: 'Customers',
                            value: dashboard!.totalCustomers
                                .toString(),
                            icon: Icons.people_alt_outlined,
                            color: const Color(0xFF4386D8),
                            onTap: openCustomers,
                          ),
                          statCard(
                            title: 'Sellers',
                            value: dashboard!.totalSellers
                                .toString(),
                            icon: Icons.storefront_outlined,
                            color: const Color(0xFFE99A42),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/sellers',
                              );
                            },
                          ),
                          statCard(
                            title: 'Products',
                            value: dashboard!.totalProducts
                                .toString(),
                            icon: Icons.inventory_2_outlined,
                            color: const Color(0xFF42A879),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/products',
                              );
                            },
                          ),
                          statCard(
                            title: 'Active Products',
                            value: dashboard!.activeProducts
                                .toString(),
                            icon: Icons.check_circle_outline,
                            color: const Color(0xFF319F9A),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/active-products',
                              );
                            },
                          ),
                          statCard(
                            title: 'Categories',
                            value: dashboard!.totalCategories
                                .toString(),
                            icon: Icons.category_outlined,
                            color: const Color(0xFF9860C5),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/categories',
                              );
                            },
                          ),
                          statCard(
                            title: 'Total Orders',
                            value: dashboard!.totalOrders
                                .toString(),
                            icon: Icons.shopping_cart_outlined,
                            color: const Color(0xFF6574C8),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/orders',
                              );
                            },
                          ),
                          statCard(
                            title: 'Pending Orders',
                            value: dashboard!.pendingOrders
                                .toString(),
                            icon: Icons.pending_actions_outlined,
                            color: const Color(0xFFE17C42),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/pending-orders',
                              );
                            },
                          ),
                          statCard(
                            title: 'Paid Order Total',
                            value: dashboard!.paidOrderTotal
                                .toString(),
                            icon: Icons.payments_outlined,
                            color: const Color(0xFF3D9B72),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/payments',
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // BANNER MANAGEMENT
                      buildBannerManagementCard(),

                      const SizedBox(height: 30),

                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 21,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius:
                              BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(width: 9),
                          const Expanded(
                            child: Text(
                              'Recent Orders',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w800,
                                color: darkPurple,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/admin/orders',
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: primary,
                            ),
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      buildRecentOrders(),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
