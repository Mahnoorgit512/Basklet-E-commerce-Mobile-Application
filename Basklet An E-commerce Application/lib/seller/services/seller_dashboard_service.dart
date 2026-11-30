
import '../../services/api_service.dart';

class SellerDashboardService {
  static Future<Map<String, dynamic>> getAnalytics() async {
    final response = await ApiService.get(
      '/seller/dashboard/analytics',
    );

    return Map<String, dynamic>.from(response);
  }
}
