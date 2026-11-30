
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:bask_let/admin/models/admin_dashboard_model.dart';
import 'package:bask_let/admin/models/admin_order_model.dart';
import '../../services/api_service.dart';

class AdminService {
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/admin/auth/login',
      body: {
        'email': email,
        'password': password,
      },
      requiresAuth: false,
    );

    final result = Map<String, dynamic>.from(response);
    final token = result['access_token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Admin login did not return an access token.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_access_token', token);

    return result;
  }

  static Future<AdminDashboardModel> getDashboard() async {
    final response = await ApiService.get(
      '/admin/dashboard/',
      isAdmin: true,
    );

    return AdminDashboardModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  // ==================== CUSTOMERS ====================

  static Future<Map<String, dynamic>> getCustomers({
    String search = '',
    String filter = 'all',
    int page = 1,
    int pageSize = 10,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };

    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (filter == 'active') {
      queryParameters['is_active'] = 'true';
    } else if (filter == 'inactive') {
      queryParameters['is_active'] = 'false';
    }

    final endpoint = Uri(
      path: '/admin/customers/',
      queryParameters: queryParameters,
    ).toString();

    final response = await ApiService.get(
      endpoint,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> getCustomerDetails(
      int customerId,
      ) async {
    final response = await ApiService.get(
      '/admin/customers/$customerId',
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateCustomerStatus(
      int customerId,
      bool isActive,
      ) async {
    final response = await ApiService.patch(
      '/admin/customers/$customerId/status',
      body: {
        'is_active': isActive,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  // ==================== PRODUCTS ====================

  static Future<Map<String, dynamic>> getProducts({
    String search = '',
    String filter = 'all',
    int page = 1,
    int pageSize = 10,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };

    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (filter == 'active') {
      queryParameters['is_active'] = 'true';
    } else if (filter == 'inactive') {
      queryParameters['is_active'] = 'false';
    }

    final endpoint = Uri(
      path: '/admin/products/',
      queryParameters: queryParameters,
    ).toString();

    final response = await ApiService.get(
      endpoint,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> getProductDetails(
      int productId,
      ) async {
    final response = await ApiService.get(
      '/admin/products/$productId',
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateProductStatus(
      int productId,
      bool isActive,
      ) async {
    final response = await ApiService.patch(
      '/admin/products/$productId/status',
      body: {
        'is_active': isActive,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  // ==================== CATEGORIES ====================

  static Future<Map<String, dynamic>> getCategories({
    String search = '',
  }) async {
    final queryParameters = <String, String>{};

    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    final endpoint = Uri(
      path: '/admin/categories/',
      queryParameters: queryParameters.isEmpty
          ? null
          : queryParameters,
    ).toString();

    final response = await ApiService.get(
      endpoint,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> createCategory({
    required String name,
    String? description,
    String? imageUrl,
  }) async {
    final response = await ApiService.post(
      '/admin/categories/',
      body: {
        'name': name,
        'description': description,
        'image_url': imageUrl,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateCategory({
    required int categoryId,
    required String name,
    String? description,
    String? imageUrl,
  }) async {
    final response = await ApiService.put(
      '/admin/categories/$categoryId',
      body: {
        'name': name,
        'description': description,
        'image_url': imageUrl,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateCategoryStatus(
      int categoryId,
      bool isActive,
      ) async {
    final response = await ApiService.patch(
      '/admin/categories/$categoryId/status',
      body: {
        'is_active': isActive,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<void> deleteCategory(int categoryId) async {
    await ApiService.delete(
      '/admin/categories/$categoryId',
      isAdmin: true,
    );
  }

  static Future<Map<String, dynamic>> getCategoryDetails(
      int categoryId,
      ) async {
    final response = await ApiService.get(
      '/admin/categories/$categoryId',
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  // ==================== BANNERS ====================

  static Future<List<dynamic>> getBanners() async {
    final response = await ApiService.get(
      '/banners/admin',
      isAdmin: true,
    );

    return List<dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> uploadBannerImage({
    required Uint8List bytes,
    required String filename,
    required String contentType,
  }) async {
    final response = await ApiService.uploadFile(
      '/admin/banners/upload-image',
      bytes: bytes,
      filename: filename,
      contentType: contentType,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> createBanner({
    required String title,
    required String imageUrl,
    bool isActive = true,
    int displayOrder = 0,
  }) async {
    final response = await ApiService.post(
      '/banners/',
      body: {
        'title': title,
        'image_url': imageUrl,
        'is_active': isActive,
        'display_order': displayOrder,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateBanner({
    required int bannerId,
    String? title,
    String? imageUrl,
    bool? isActive,
    int? displayOrder,
  }) async {
    final body = <String, dynamic>{};

    if (title != null) body['title'] = title;
    if (imageUrl != null) body['image_url'] = imageUrl;
    if (isActive != null) body['is_active'] = isActive;
    if (displayOrder != null) {
      body['display_order'] = displayOrder;
    }

    final response = await ApiService.put(
      '/banners/$bannerId',
      body: body,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateBannerStatus(
      int bannerId,
      bool isActive,
      ) async {
    return updateBanner(
      bannerId: bannerId,
      isActive: isActive,
    );
  }

  static Future<void> deleteBanner(int bannerId) async {
    await ApiService.delete(
      '/banners/$bannerId',
      isAdmin: true,
    );
  }

  // ==================== ORDERS ====================

  static Future<Map<String, dynamic>> getOrders({
    String search = '',
    String status = 'all',
    String paymentStatus = 'all',
    int page = 1,
    int pageSize = 10,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };

    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (status != 'all') {
      queryParameters['status'] = status;
    }

    if (paymentStatus != 'all') {
      queryParameters['payment_status'] = paymentStatus;
    }

    final endpoint = Uri(
      path: '/admin/orders/',
      queryParameters: queryParameters,
    ).toString();

    final response = await ApiService.get(
      endpoint,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> getOrderDetails(
      int orderId,
      ) async {
    final response = await ApiService.get(
      '/admin/orders/$orderId',
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateOrderStatus(
      int orderId,
      String status,
      ) async {
    final response = await ApiService.patch(
      '/admin/orders/$orderId/status',
      body: {
        'status': status,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updatePaymentStatus(
      int orderId,
      String paymentStatus,
      ) async {
    final response = await ApiService.patch(
      '/admin/orders/$orderId/payment-status',
      body: {
        'payment_status': paymentStatus,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  // ==================== SELLERS ====================

  static Future<Map<String, dynamic>> getSellerApplications({
    String? search,
    String? status,
    int page = 1,
    int pageSize = 10,
  }) async {
    String endpoint =
        '/admin/sellers/?page=$page&page_size=$pageSize';

    if (search != null && search.trim().isNotEmpty) {
      endpoint += '&search=${Uri.encodeComponent(search.trim())}';
    }

    if (status != null && status != 'All') {
      endpoint += '&status=${Uri.encodeComponent(status.toLowerCase())}';
    }

    final response = await ApiService.get(
      endpoint,
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> getSellerApplicationDetails(
      int applicationId,
      ) async {
    final response = await ApiService.get(
      '/admin/sellers/$applicationId',
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> decideSellerApplication({
    required int applicationId,
    required String status,
    String? rejectionReason,
  }) async {
    final response = await ApiService.patch(
      '/admin/sellers/$applicationId/decision',
      body: {
        'status': status.toLowerCase(),
        'rejection_reason': rejectionReason,
      },
      isAdmin: true,
    );

    return Map<String, dynamic>.from(response);
  }

  // ==================== PASSWORD ====================

  static Future<String> forgotPassword({
    required String email,
  }) async {
    final response = await ApiService.post(
      '/admin/auth/forgot-password',
      body: {
        'email': email,
      },
      requiresAuth: false,
    );

    final result = Map<String, dynamic>.from(response);

    return result['message']?.toString() ??
        'If an active admin account exists, a reset email will be sent.';
  }

  static Future<String> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await ApiService.post(
      '/admin/auth/reset-password',
      body: {
        'token': token,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
      requiresAuth: false,
    );

    final result = Map<String, dynamic>.from(response);

    return result['message']?.toString() ??
        'Password reset successfully.';
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_access_token');
  }
}
