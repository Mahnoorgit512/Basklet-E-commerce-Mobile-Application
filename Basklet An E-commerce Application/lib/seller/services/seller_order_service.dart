import '../../services/api_service.dart';
import '../models/seller_order_model.dart';

class SellerOrderService {
  // GET SELLER ORDERS
  static Future<Map<String, dynamic>> getOrders({
    int page = 1,
    int pageSize = 10,
    String? status,
  }) async {
    String endpoint =
        '/seller/orders/?page=$page&page_size=$pageSize';

    if (status != null && status != 'All') {
      endpoint +=
      '&status=${Uri.encodeComponent(status.toLowerCase())}';
    }

    final response = await ApiService.get(endpoint);

    return Map<String, dynamic>.from(response);
  }

  // GET SELLER ORDER DETAILS
  static Future<SellerOrderModel> getOrderDetails(
      int orderId,
      ) async {
    final response = await ApiService.get(
      '/seller/orders/$orderId',
    );

    return SellerOrderModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  // GET SELLER FULFILLMENT DETAILS
  static Future<Map<String, dynamic>> getFulfillment(
      int orderId,
      ) async {
    final response = await ApiService.get(
      '/seller/orders/$orderId/fulfillment',
    );

    return Map<String, dynamic>.from(response);
  }

  // UPDATE SELLER FULFILLMENT STATUS
  static Future<Map<String, dynamic>> updateFulfillment({
    required int orderId,
    required String status,
    String? rejectionReason,
    String? courierName,
    String? trackingNumber,
  }) async {
    final Map<String, dynamic> body = {
      'status': status,
    };

    if (rejectionReason != null) {
      body['rejection_reason'] = rejectionReason;
    }

    if (courierName != null) {
      body['courier_name'] = courierName;
    }

    if (trackingNumber != null) {
      body['tracking_number'] = trackingNumber;
    }

    final response = await ApiService.patch(
      '/seller/orders/$orderId/fulfillment',
      body: body,
    );

    return Map<String, dynamic>.from(response);
  }

  // CONFIRM COD CASH COLLECTION
  static Future<Map<String, dynamic>> updateCODPayment({
    required int orderId,
    required String status,
  }) async {
    final response = await ApiService.patch(
      '/seller/orders/$orderId/cod-payment',
      body: {
        'status': status,
      },
    );

    return Map<String, dynamic>.from(response);
  }
}