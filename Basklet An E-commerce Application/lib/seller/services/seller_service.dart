import '../../services/api_service.dart';

class SellerService {
  static Future<Map<String, dynamic>> submitApplication({
    required String businessName,
    required String ownerName,
    required String phone,
    required String businessEmail,
    required String businessType,
    required String businessDescription,
    required String businessAddress,
    required String city,
    String? state,
    String? postalCode,
    String? taxId,
    String? identityDocumentUrl,
  }) async {
    final response = await ApiService.post(
      '/seller/applications/',
      body: {
        'business_name': businessName,
        'owner_name': ownerName,
        'phone': phone,
        'business_email': businessEmail,
        'business_type': businessType,
        'business_description': businessDescription,
        'business_address': businessAddress,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'tax_id': taxId,
        'identity_document_url': identityDocumentUrl,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> getMyApplication() async {
    final response = await ApiService.get(
      '/seller/applications/me',
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> resubmitApplication({
    required String businessName,
    required String ownerName,
    required String phone,
    required String businessEmail,
    required String businessType,
    required String businessDescription,
    required String businessAddress,
    required String city,
    String? state,
    String? postalCode,
    String? taxId,
    String? identityDocumentUrl,
  }) async {
    final response = await ApiService.put(
      '/seller/applications/me',
      body: {
        'business_name': businessName,
        'owner_name': ownerName,
        'phone': phone,
        'business_email': businessEmail,
        'business_type': businessType,
        'business_description': businessDescription,
        'business_address': businessAddress,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'tax_id': taxId,
        'identity_document_url': identityDocumentUrl,
      },
    );

    return Map<String, dynamic>.from(response);
  }
}
