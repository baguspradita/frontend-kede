import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cart_model.dart';
import '../services/token_manager.dart';

class CartService {
  // Get cart
  static Future<Map<String, dynamic>> getCart() async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cart}'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final cart = Cart.fromJson(data['data'] ?? data);
        return {
          'success': true,
          'data': cart,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load cart',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Add item to cart
  static Future<Map<String, dynamic>> addItem({
    required int productId,
    required int quantity,
  }) async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cart}items'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final cart = data['data'] != null ? Cart.fromJson(data['data']) : null;
        return {
          'success': true,
          'message': data['message'] ?? 'Item added to cart',
          'data': cart,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to add item',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Update cart item quantity
  static Future<Map<String, dynamic>> updateItem({
    required int itemId,
    required int quantity,
  }) async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cart}items/$itemId'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'quantity': quantity,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final cart = data['data'] != null ? Cart.fromJson(data['data']) : null;
        return {
          'success': true,
          'message': data['message'] ?? 'Cart updated',
          'data': cart,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update cart',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Remove item from cart
  static Future<Map<String, dynamic>> removeItem(int itemId) async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cart}items/$itemId'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Item removed',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to remove item',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Clear cart
  static Future<Map<String, dynamic>> clearCart() async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cart}'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Cart cleared',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to clear cart',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }
}
