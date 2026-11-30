
class ReviewModel {
  final int id;
  final int userId;
  final int productId;
  final String reviewerName;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.reviewerName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      productId: int.parse(json['product_id'].toString()),
      reviewerName: json['reviewer_name']?.toString() ?? 'Customer',
      rating: int.tryParse(json['rating'].toString()) ?? 0,
      comment: json['comment']?.toString(),
      createdAt: DateTime.parse(json['created_at'].toString()),
    );
  }
}

class ProductRatingSummary {
  final int productId;
  final double averageRating;
  final int reviewCount;
  final int rating1;
  final int rating2;
  final int rating3;
  final int rating4;
  final int rating5;

  ProductRatingSummary({
    required this.productId,
    required this.averageRating,
    required this.reviewCount,
    required this.rating1,
    required this.rating2,
    required this.rating3,
    required this.rating4,
    required this.rating5,
  });

  factory ProductRatingSummary.fromJson(Map<String, dynamic> json) {
    return ProductRatingSummary(
      productId: int.parse(json['product_id'].toString()),
      averageRating: double.tryParse(json['average_rating'].toString()) ?? 0,
      reviewCount: int.tryParse(json['review_count'].toString()) ?? 0,
      rating1: int.tryParse(json['rating_1'].toString()) ?? 0,
      rating2: int.tryParse(json['rating_2'].toString()) ?? 0,
      rating3: int.tryParse(json['rating_3'].toString()) ?? 0,
      rating4: int.tryParse(json['rating_4'].toString()) ?? 0,
      rating5: int.tryParse(json['rating_5'].toString()) ?? 0,
    );
  }
}
