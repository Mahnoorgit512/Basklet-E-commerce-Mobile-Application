import 'package:flutter/foundation.dart';

import '../models/home_models.dart';
import 'api_service.dart';

class PersonalizationService {
  static Future<List<HomeProduct>> getRecommendations({
    int limit = 20,
  }) async {
    final response = await ApiService.get(
      '/personalization/recommendations?limit=$limit',
    );

    if (response is! Map || response['items'] is! List) {
      return [];
    }

    return (response['items'] as List).map((rawItem) {
      final item = Map<String, dynamic>.from(rawItem);

      return HomeProduct.fromJson(
        item,
        categoryName: item['category_name']?.toString() ?? 'Other',
      );
    }).toList();
  }

  static Future<void> addInterest(int categoryId) async {
    try {
      final current = await ApiService.get(
        '/personalization/interests',
      );

      final ids = <int>[];

      if (current is Map && current['items'] is List) {
        for (final rawItem in current['items'] as List) {
          final item = Map<String, dynamic>.from(rawItem);

          final id = int.tryParse(
            item['category_id'].toString(),
          );

          if (id != null && !ids.contains(id)) {
            ids.add(id);
          }
        }
      }

      if (!ids.contains(categoryId)) {
        ids.add(categoryId);
      }

      await ApiService.put(
        '/personalization/interests',
        body: {
          'category_ids': ids,
        },
      );
    } catch (e) {
      debugPrint('Customer interest was not saved: $e');
    }
  }

  static Future<void> recordActivity({
    required String activityType,
    int? productId,
    int? categoryId,
    String? searchQuery,
  }) async {
    try {
      await ApiService.post(
        '/personalization/activity',
        body: {
          'activity_type': activityType,
          if (productId != null) 'product_id': productId,
          if (categoryId != null) 'category_id': categoryId,
          if (searchQuery != null) 'search_query': searchQuery,
        },
      );
    } catch (e) {
      // Analytics must never interrupt a customer's shopping session.
      debugPrint('Personalization activity was not recorded: $e');
    }
  }
}