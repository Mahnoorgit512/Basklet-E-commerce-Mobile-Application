class SellerProductModel {
  final int id;
  final int? sellerId;
  final int? categoryId;
  final String name;
  final String? description;
  final double price;
  final int stockQuantity;
  final String? imageUrl;
  final bool isActive;
  final String? createdAt;

  SellerProductModel({
    required this.id,
    this.sellerId,
    this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    required this.isActive,
    this.createdAt,
  });

  factory SellerProductModel.fromJson(Map<String, dynamic> json) {
    return SellerProductModel(
      id: json['id'],
      sellerId: json['seller_id'],
      categoryId: json['category_id'],
      name: json['name'] ?? '',
      description: json['description'],
      price: double.tryParse(json['price'].toString()) ?? 0,
      stockQuantity: json['stock_quantity'] ?? 0,
      imageUrl: json['image_url'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'],
    );
  }
}