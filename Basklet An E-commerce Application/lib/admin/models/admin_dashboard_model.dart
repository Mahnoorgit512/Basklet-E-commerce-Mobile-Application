
class AdminDashboardModel {
  final int totalCustomers;
  final int totalSellers;
  final int totalProducts;
  final int activeProducts;
  final int totalCategories;
  final int totalOrders;
  final int pendingOrders;
  final double paidOrderTotal;
  final List<RecentOrderModel> recentOrders;

  AdminDashboardModel({
    required this.totalCustomers,
    required this.totalSellers,
    required this.totalProducts,
    required this.activeProducts,
    required this.totalCategories,
    required this.totalOrders,
    required this.pendingOrders,
    required this.paidOrderTotal,
    required this.recentOrders,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] ?? {};

    return AdminDashboardModel(
      totalCustomers: stats['total_customers'] ?? 0,
      totalSellers: stats['total_sellers'] ?? 0,
      totalProducts: stats['total_products'] ?? 0,
      activeProducts: stats['active_products'] ?? 0,
      totalCategories: stats['total_categories'] ?? 0,
      totalOrders: stats['total_orders'] ?? 0,
      pendingOrders: stats['pending_orders'] ?? 0,
      paidOrderTotal: double.tryParse(
        stats['paid_order_total'].toString(),
      ) ??
          0.0,
      recentOrders: (json['recent_orders'] as List? ?? [])
          .map((item) => RecentOrderModel.fromJson(item))
          .toList(),
    );
  }
}

class RecentOrderModel {
  final int id;
  final String orderNumber;
  final String customerName;
  final String customerEmail;
  final double total;
  final String status;
  final String paymentStatus;
  final String createdAt;

  RecentOrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerEmail,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
  });

  factory RecentOrderModel.fromJson(Map<String, dynamic> json) {
    return RecentOrderModel(
      id: json['id'] ?? 0,
      orderNumber: json['order_number'] ?? '',
      customerName: json['full_name'] ?? '',
      customerEmail: json['customer_email'] ?? '',
      total: double.tryParse(json['total'].toString()) ?? 0.0,
      status: json['status'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}
