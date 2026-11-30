class AdminOrderItemModel {
  final int id;
  final int? productId;
  final String productName;
  final int quantity;
  final double price;

  AdminOrderItemModel({
    required this.id,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory AdminOrderItemModel.fromJson(Map<String, dynamic> json) {
    return AdminOrderItemModel(
      id: json['id'] ?? 0,
      productId: json['product_id'],
      productName: json['product_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}

class AdminOrderModel {
  final int id;
  final String orderNumber;
  final int userId;
  final String customerEmail;
  final String fullName;
  final String? phone;
  final String? shippingAddress;
  final double total;
  String status;
  String paymentStatus;
  final String createdAt;
  final List<AdminOrderItemModel> items;

  AdminOrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.customerEmail,
    required this.fullName,
    this.phone,
    this.shippingAddress,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    required this.items,
  });

  factory AdminOrderModel.fromJson(Map<String, dynamic> json) {
    return AdminOrderModel(
      id: json['id'] ?? 0,
      orderNumber: json['order_number'] ?? '',
      userId: json['user_id'] ?? 0,
      customerEmail: json['customer_email'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'],
      shippingAddress: json['shipping_address'],
      total: double.tryParse(json['total'].toString()) ?? 0.0,
      status: json['status'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      createdAt: json['created_at'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((item) => AdminOrderItemModel.fromJson(item))
          .toList(),
    );
  }
}