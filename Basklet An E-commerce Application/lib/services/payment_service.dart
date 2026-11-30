import 'api_service.dart';

class PaymentService {
  static Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await ApiService.get('/payment-methods/');

    if (response is! List) {
      throw Exception('Invalid payment methods response.');
    }

    return response.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }
}