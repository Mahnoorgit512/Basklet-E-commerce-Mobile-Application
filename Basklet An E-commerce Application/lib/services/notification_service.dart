
import '../services/api_service.dart';

class NotificationService {
  static Future<Map<String, dynamic>> getNotifications() async {
    final response = await ApiService.get('/notifications/');

    if (response is! Map) {
      throw Exception('Invalid notifications response.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> markAsRead(int notificationId) async {
    final response = await ApiService.patch(
      '/notifications/$notificationId/read',
    );

    if (response is! Map) {
      throw Exception('Invalid notification response.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<void> markAllAsRead() async {
    await ApiService.patch('/notifications/read-all');
  }

  static Future<void> deleteNotification(int notificationId) async {
    await ApiService.delete('/notifications/$notificationId');
  }

  static Future<void> deleteAllNotifications() async {
    await ApiService.delete('/notifications/all');
  }
}
