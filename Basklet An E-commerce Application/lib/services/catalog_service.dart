import '../models/home_models.dart';
import 'api_service.dart';

class CatalogService {
  static List<dynamic> _extractList(dynamic response) {
    if (response is List) {
      return response;
    }

    if (response is Map<String, dynamic>) {
      if (response['items'] is List) {
        return response['items'];
      }

      if (response['products'] is List) {
        return response['products'];
      }

      if (response['categories'] is List) {
        return response['categories'];
      }

      if (response['banners'] is List) {
        return response['banners'];
      }

      if (response['data'] is List) {
        return response['data'];
      }
    }

    return [];
  }

  static Future<List<HomeCategory>> getCategories() async {
    final response = await ApiService.get(
      '/catalog/categories',
      requiresAuth: false,
    );

    return _extractList(response)
        .map((item) => HomeCategory.fromJson(
      Map<String, dynamic>.from(item),
    ))
        .toList();
  }

  static Future<List<HomeProduct>> getProducts({
    String? search,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String sortBy = 'newest',
    int page = 1,
    int pageSize = 100,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
      'sort_by': sortBy,
    };

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (categoryId != null && categoryId.isNotEmpty) {
      queryParameters['category_id'] = categoryId;
    }

    if (minPrice != null) {
      queryParameters['min_price'] = minPrice.toString();
    }

    if (maxPrice != null) {
      queryParameters['max_price'] = maxPrice.toString();
    }

    final query = Uri(queryParameters: queryParameters).query;

    final response = await ApiService.get(
      '/catalog/products?$query',
      requiresAuth: false,
    );

    final products = _extractList(response);

    final categories = await getCategories();

    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };

    return products.map((item) {
      final json = Map<String, dynamic>.from(item);
      final categoryId = json['category_id']?.toString() ?? '';

      return HomeProduct.fromJson(
        json,
        categoryName: categoryNames[categoryId] ?? 'Other',
      );
    }).toList();
  }

  static Future<HomeProduct> getProductDetails(String productId) async {
    final response = await ApiService.get(
      '/catalog/products/$productId',
      requiresAuth: false,
    );

    final json = Map<String, dynamic>.from(response);

    String categoryName = 'Other';

    final categoryId = json['category_id']?.toString();

    if (categoryId != null) {
      final categories = await getCategories();

      for (final category in categories) {
        if (category.id == categoryId) {
          categoryName = category.name;
          break;
        }
      }
    }

    return HomeProduct.fromJson(
      json,
      categoryName: categoryName,
    );
  }

  static Future<List<HomeBanner>> getBanners() async {
    final response = await ApiService.get(
      '/banners/',
      requiresAuth: false,
    );

    return _extractList(response)
        .map((item) => HomeBanner.fromJson(
      Map<String, dynamic>.from(item),
    ))
        .toList();
  }
}