class HomeCategory {
  final String id;
  final String name;
  final String image;

  HomeCategory({
    required this.id,
    required this.name,
    this.image = '',
  });

  factory HomeCategory.fromJson(Map<String, dynamic> json) {
    return HomeCategory(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? 'Category',
      image: json['image_url']?.toString() ?? '',
    );
  }
}

class HomeBanner {
  final String id;
  final String title;
  final String subtitle;
  final String buttonText;
  final String image;
  final String navigationTarget;

  HomeBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    this.buttonText = 'Shop Now',
    required this.image,
    this.navigationTarget = '',
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    return HomeBanner(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      buttonText: json['button_text']?.toString() ?? 'Shop Now',
      image: json['image_url']?.toString() ?? '',
      navigationTarget: json['navigation_target']?.toString() ?? '',
    );
  }
}

class HomeProduct {
  final String id;
  final String name;
  final double price;
  final double? oldPrice;
  final String image;
  final double rating;
  final int reviews;
  final String category;
  final String categoryId;
  final String description;
  final int stockQuantity;

  HomeProduct({
    required this.id,
    required this.name,
    required this.price,
    this.oldPrice,
    required this.image,
    this.rating = 0,
    this.reviews = 0,
    required this.category,
    this.categoryId = '',
    this.description = '',
    this.stockQuantity = 0,
  });

  factory HomeProduct.fromJson(
      Map<String, dynamic> json, {
        String categoryName = 'Other',
      }) {
    return HomeProduct(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0,
      oldPrice: json['old_price'] == null
          ? null
          : double.tryParse(json['old_price'].toString()),
      image: json['image_url']?.toString() ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '') ?? 0,
      reviews: int.tryParse(json['reviews']?.toString() ?? '') ?? 0,
      category: json['category_name']?.toString() ?? categoryName,
      categoryId: json['category_id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      stockQuantity: int.tryParse(
        json['stock_quantity']?.toString() ?? '',
      ) ??
          0,
    );
  }
}