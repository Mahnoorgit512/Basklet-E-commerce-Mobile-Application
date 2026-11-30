import 'package:flutter/material.dart';
import 'api_service.dart';

class AddressService {
  static Future<List<Map<String, dynamic>>> getAddresses() async {
    final response = await ApiService.get('/addresses/');

    if (response is! List) {
      throw Exception('Invalid addresses response.');
    }

    return response.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  static Future<Map<String, dynamic>> addAddress({
    required String fullName,
    required String phone,
    required String addressLine,
    required String city,
    String? state,
    String? postalCode,
    required String addressType,
    required bool isDefault,
  }) async {
    final response = await ApiService.post(
      '/addresses/',
      body: {
        'full_name': fullName,
        'phone': phone,
        'address_line': addressLine,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'address_type': addressType,
        'is_default': isDefault,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> updateAddress(
      int id, {
        required String fullName,
        required String phone,
        required String addressLine,
        required String city,
        String? state,
        String? postalCode,
        required String addressType,
        required bool isDefault,
      }) async {
    final response = await ApiService.put(
      '/addresses/$id',
      body: {
        'full_name': fullName,
        'phone': phone,
        'address_line': addressLine,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'address_type': addressType,
        'is_default': isDefault,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  static Future<void> setDefault(int id) async {
    await ApiService.patch('/addresses/$id/default');
  }

  static Future<void> deleteAddress(int id) async {
    await ApiService.delete('/addresses/$id');
  }
}