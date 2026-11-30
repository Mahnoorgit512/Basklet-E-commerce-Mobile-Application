
import '../services/api_service.dart';

class OrderService {
  static Future<List<Map<String, dynamic>>> getOrders() async {
    final response = await ApiService.get('/orders');

    if (response is! List) {
      throw Exception('Invalid orders response.');
    }

    return response.map((order) {
      return Map<String, dynamic>.from(order);
    }).toList();
  }

  static Future<Map<String, dynamic>> getOrder(int orderId) async {
    final response = await ApiService.get('/orders/$orderId');

    if (response is! Map) {
      throw Exception('Invalid order response.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> getTracking(int orderId) async {
    final response = await ApiService.get(
      '/tracking/orders/$orderId',
    );

    if (response is! Map) {
      throw Exception('Invalid tracking response.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> cancelOrder(
      int orderId, {
        String? reason,
      }) async {
    final response = await ApiService.patch(
      '/orders/$orderId/cancel',
      body: {
        'reason': reason,
      },
    );

    if (response is! Map) {
      throw Exception('Invalid cancellation response.');
    }

    return Map<String, dynamic>.from(response);
  }
}
