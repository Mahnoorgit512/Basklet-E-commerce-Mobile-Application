
import 'api_service.dart';

class SupportService {
  static Future<List<dynamic>> getTickets() async {
    final response = await ApiService.get('/support/tickets');

    if (response is! List) {
      throw Exception('Invalid support tickets response.');
    }

    return response;
  }

  static Future<Map<String, dynamic>> getTicket(int ticketId) async {
    final response = await ApiService.get('/support/tickets/$ticketId');

    if (response is! Map) {
      throw Exception('Invalid support ticket response.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> createTicket({
    required String subject,
    required String category,
    required String message,
  }) async {
    final response = await ApiService.post(
      '/support/tickets',
      body: {
        'subject': subject,
        'category': category,
        'message': message,
      },
    );

    if (response is! Map) {
      throw Exception('Invalid response while creating ticket.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> sendMessage({
    required int ticketId,
    required String message,
  }) async {
    final response = await ApiService.post(
      '/support/tickets/$ticketId/messages',
      body: {
        'message': message,
      },
    );

    if (response is! Map) {
      throw Exception('Invalid response while sending message.');
    }

    return Map<String, dynamic>.from(response);
  }

  static Future<Map<String, dynamic>> closeTicket(int ticketId) async {
    final response = await ApiService.patch(
      '/support/tickets/$ticketId/close',
    );

    if (response is! Map) {
      throw Exception('Invalid response while closing ticket.');
    }

    return Map<String, dynamic>.from(response);
  }
}
