import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_manager.dart';

class OrderService {
  /// Create an order (checkout)
  /// body: { "address_id": int, "payment_method": "credit_card" | "cod", "notes": "..." }
  static Future<Map<String, dynamic>> createOrder({
    required int addressId,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'address_id': addressId,
          'payment_method': paymentMethod,
          'items': items,
          if (notes != null) 'notes': notes,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to create order',
        'errors': data['errors']
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
