import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/order_model.dart';
import 'token_manager.dart';

class OrderService {
  /// Get all orders for the authenticated user
  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final rawList = data['data'];
        if (rawList is! List) {
          return {
            'success': false,
            'message': 'Unexpected response format: data is not a list',
          };
        }

        final List<Order> orders = rawList.map((json) {
          try {
            return Order.fromJson(json as Map<String, dynamic>);
          } catch (e) {
            // Keep this print because it helps diagnose backend field mismatches.
            print('Error parsing order: $e');
            print('Order JSON: $json');
            rethrow;
          }
        }).toList();
        return {'success': true, 'data': orders, 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to fetch orders',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get single order details
  static Future<Map<String, dynamic>> getOrder(int orderId) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}$orderId'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final Order order = Order.fromJson(data['data']);
        return {'success': true, 'data': order, 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to fetch order',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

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

  /// Cancel an order
  static Future<Map<String, dynamic>> cancelOrder(int orderId) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}$orderId/cancel'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to cancel order',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
