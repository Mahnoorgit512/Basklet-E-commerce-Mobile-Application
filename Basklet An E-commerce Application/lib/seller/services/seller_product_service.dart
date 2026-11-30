
import 'dart:typed_data';

import '../../services/api_service.dart';
import '../models/seller_product_model.dart';

class SellerProductService {
  static Future<Map<String, dynamic>> getProducts({
    String? search,
    bool? isActive,
    int page = 1,
    int pageSize = 10,
  }) async {
    String endpoint =
        '/seller/products/?page=$page&page_size=$pageSize';

    if (search != null && search.trim().isNotEmpty) {
      endpoint += '&search=${Uri.encodeComponent(search.trim())}';
    }

    if (isActive != null) {
      endpoint += '&is_active=$isActive';
    }

    final response = await ApiService.get(endpoint);

    return Map<String, dynamic>.from(response);
  }

  static Future<SellerProductModel> getProductDetails(int id) async {
    final response = await ApiService.get('/seller/products/$id');

    return SellerProductModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  // Upload a product image and return its backend image path.
  static Future<String> uploadProductImage({
    required Uint8List bytes,
    required String filename,
  }) async {
    final extension = filename.split('.').last.toLowerCase();

    final contentTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
    };

    final contentType = contentTypes[extension];

    if (contentType == null) {
      throw Exception('Only JPG, JPEG, PNG, and WEBP images are allowed.');
    }

    final response = await ApiService.uploadFile(
      '/seller/products/upload-image',
      bytes: bytes,
      filename: filename,
      contentType: contentType,
      fieldName: 'file',
    );

    final result = Map<String, dynamic>.from(response);
    final imageUrl = result['image_url'];

    if (imageUrl == null || imageUrl.toString().isEmpty) {
      throw Exception('The server did not return an image URL.');
    }

    return imageUrl.toString();
  }

  static Future<SellerProductModel> addProduct({
    required String name,
    String? description,
    int? categoryId,
    required double price,
    required int stockQuantity,
    String? imageUrl,
  }) async {
    final response = await ApiService.post(
      '/seller/products/',
      body: {
        'name': name,
        'description': description,
        'category_id': categoryId,
        'price': price,
        'stock_quantity': stockQuantity,
        'image_url': imageUrl,
      },
    );

    return SellerProductModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  static Future<SellerProductModel> updateProduct({
    required int id,
    required String name,
    String? description,
    int? categoryId,
    required double price,
    required int stockQuantity,
    String? imageUrl,
  }) async {
    final response = await ApiService.put(
      '/seller/products/$id',
      body: {
        'name': name,
        'description': description,
        'category_id': categoryId,
        'price': price,
        'stock_quantity': stockQuantity,
        'image_url': imageUrl,
      },
    );

    return SellerProductModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  static Future<void> updateProductStatus({
    required int id,
    required bool isActive,
  }) async {
    await ApiService.patch(
      '/seller/products/$id/status',
      body: {
        'is_active': isActive,
      },
    );
  }

  static Future<void> deleteProduct(int id) async {
    await ApiService.delete('/seller/products/$id');
  }
}
