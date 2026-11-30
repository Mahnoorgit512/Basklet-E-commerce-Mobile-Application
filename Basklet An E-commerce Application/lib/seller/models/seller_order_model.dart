
class SellerOrderItemModel {
  final int? productId;
  final String productName;
  final String? imageUrl;
  final double price;
  final int quantity;
  final double subtotal;

  SellerOrderItemModel({
    this.productId,
    required this.productName,
    this.imageUrl,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  factory SellerOrderItemModel.fromJson(Map<String, dynamic> json) {
    return SellerOrderItemModel(
      productId: json['product_id'],
      productName: json['product_name'] ?? 'Product',
      imageUrl: json['image_url'],
      price: double.tryParse('${json['price']}') ?? 0,
      quantity: json['quantity'] ?? 0,
      subtotal: double.tryParse('${json['subtotal']}') ?? 0,
    );
  }
}

class SellerOrderModel {
  final int orderId;
  final String status;
  final String? paymentStatus;
  final DateTime? createdAt;
  final double sellerSubtotal;
  final List<SellerOrderItemModel> items;

  SellerOrderModel({
    required this.orderId,
    required this.status,
    this.paymentStatus,
    this.createdAt,
    required this.sellerSubtotal,
    required this.items,
  });

  factory SellerOrderModel.fromJson(Map<String, dynamic> json) {
    return SellerOrderModel(
      orderId: json['order_id'],
      status: json['status'] ?? 'pending',
      paymentStatus: json['payment_status'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at']),
      sellerSubtotal:
      double.tryParse('${json['seller_subtotal']}') ?? 0,
      items: (json['items'] as List? ?? [])
          .map((item) => SellerOrderItemModel.fromJson(
        Map<String, dynamic>.from(item),
      ))
          .toList(),
    );
  }
}
