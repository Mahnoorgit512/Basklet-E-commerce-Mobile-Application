
import '../services/api_service.dart';

class TrackingService {
  static Future<Map<String, dynamic>> getTracking(int orderId) async {
    final response = await ApiService.get('/tracking/orders/$orderId');

    if (response is! Map) {
      throw Exception('Invalid tracking response.');
    }

    return Map<String, dynamic>.from(response);
  }
}
