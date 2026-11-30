
import '../../services/api_service.dart';

class SellerProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    final response = await ApiService.get(
      '/seller/applications/profile',
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateProfile({
    required Map<String, dynamic> data,
  }) async {
    final response = await ApiService.patch(
      '/seller/applications/profile',
      body: data,
    );

    return Map<String, dynamic>.from(response);
  }
}
