
import '../models/review_models.dart';
import 'api_service.dart';

class ReviewService {
  static Future<List<ReviewModel>> getProductReviews(
      int productId,
      ) async {
    final response = await ApiService.get(
      '/reviews/product/$productId',
      requiresAuth: false,
    );

    if (response is! List) {
      throw Exception('Invalid reviews response.');
    }

    return response
        .map(
          (item) => ReviewModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  static Future<ProductRatingSummary> getProductRatingSummary(
      int productId,
      ) async {
    final response = await ApiService.get(
      '/reviews/product/$productId/summary',
      requiresAuth: false,
    );

    return ProductRatingSummary.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  static Future<ReviewModel> createReview({
    required int productId,
    required int rating,
    String? comment,
  }) async {
    final response = await ApiService.post(
      '/reviews/$productId',
      body: {
        'rating': rating,
        'comment': comment,
      },
    );

    return ReviewModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  static Future<ReviewModel> updateReview({
    required int productId,
    required int rating,
    String? comment,
  }) async {
    final response = await ApiService.put(
      '/reviews/$productId',
      body: {
        'rating': rating,
        'comment': comment,
      },
    );

    return ReviewModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  static Future<void> deleteReview(int productId) async {
    await ApiService.delete('/reviews/$productId');
  }
}
