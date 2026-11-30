import '../models/home_models.dart';
import 'api_service.dart';

class CartService {
  static Future<Map<String, dynamic>> getCart() async {
    final response = await ApiService.get('/cart/');
    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> addItem(
      int productId,
      int quantity,
      ) async {
    final response = await ApiService.post(
      '/cart/items',
      body: {
        'product_id': productId,
        'quantity': quantity,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateItem(
      int productId,
      int quantity,
      ) async {
    final response = await ApiService.patch(
      '/cart/items/$productId',
      body: {
        'quantity': quantity,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<void> removeItem(int productId) async {
    await ApiService.delete('/cart/items/$productId');
  }

  static List<HomeProduct> parseProducts(Map<String, dynamic> response) {
    final rawItems = response['items'];

    if (rawItems is! List) {
      throw Exception('Invalid cart response.');
    }

    return rawItems.map((rawItem) {
      final item = Map<String, dynamic>.from(rawItem);

      return HomeProduct.fromJson({
        'id': item['product_id'],
        'name': item['name'],
        'price': item['price'],
        'image_url': item['image_url'],
        'category_name': 'Other',
        'rating': 0,
        'reviews': 0,
        'description': '',
        'stock_quantity': 0,
      });
    }).toList();
  }
}