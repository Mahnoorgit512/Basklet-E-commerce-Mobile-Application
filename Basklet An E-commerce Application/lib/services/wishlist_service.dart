
import '../models/home_models.dart';
import 'api_service.dart';

class WishlistService {
  static Future<List<HomeProduct>> getWishlist() async {
    final response = await ApiService.get('/wishlist/');

    if (response is! List) {
      throw Exception('Invalid wishlist response.');
    }

    return response.map((item) {
      return HomeProduct.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  static Future<HomeProduct> addToWishlist(String productId) async {
    final response = await ApiService.post('/wishlist/$productId');

    return HomeProduct.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  static Future<void> removeFromWishlist(String productId) async {
    await ApiService.delete('/wishlist/$productId');
  }
}
