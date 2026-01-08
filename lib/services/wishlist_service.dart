import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product_model.dart';
import '../services/token_manager.dart';

class WishlistService {
  // Get all wishlist items
  static Future<Map<String, dynamic>> getWishlist({
    int? page,
    int? limit,
  }) async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Authentication required',
        };
      }

      var url = '${ApiConfig.baseUrl}${ApiConfig.favorites}';
      final queryParams = <String, String>{};
      
      if (page != null) queryParams['page'] = page.toString();
      if (limit != null) queryParams['limit'] = limit.toString();
      
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<Product> products = [];
        
        // Handle paginated response
        if (data['data'] is List) {
          products = (data['data'] as List).map((item) {
            // The API returns favorite objects with product inside
            if (item['product'] != null) {
              return Product.fromJson(item['product']);
            }
            return Product.fromJson(item);
          }).toList();
        }

        return {
          'success': true,
          'data': products,
          'meta': data['meta'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load wishlist',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Add product to wishlist
  static Future<Map<String, dynamic>> addToWishlist(int productId) async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Authentication required',
        };
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.favorites}'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'product_id': productId,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': data['message'] ?? 'Added to wishlist',
          'data': data['data'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to add to wishlist',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Remove product from wishlist
  static Future<Map<String, dynamic>> removeFromWishlist(int productId) async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Authentication required',
        };
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.favorites}$productId'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Removed from wishlist',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to remove from wishlist',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Check if product is in wishlist
  static Future<bool> isInWishlist(int productId) async {
    try {
      final result = await getWishlist();
      if (result['success'] && result['data'] != null) {
        final products = result['data'] as List<Product>;
        return products.any((product) => product.id == productId);
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
