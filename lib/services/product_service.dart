import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product_model.dart';
import '../services/token_manager.dart';

class ProductService {
  // Get all products
  static Future<Map<String, dynamic>> getProducts({
    int? page,
    int? limit,
    int? categoryId,
  }) async {
    try {
      final token = await TokenManager.getToken();
      
      var url = '${ApiConfig.baseUrl}${ApiConfig.products}';
      final queryParams = <String, String>{};
      
      if (page != null) queryParams['page'] = page.toString();
      if (limit != null) queryParams['limit'] = limit.toString();
      if (categoryId != null) queryParams['category'] = categoryId.toString();
      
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
        
        // Handle both array and paginated response
        if (data is List) {
          products = data.map((item) => Product.fromJson(item)).toList();
        } else if (data['data'] is List) {
          products = (data['data'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'data': products,
          'meta': data is Map ? data['meta'] : null,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load products',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Search products
  static Future<Map<String, dynamic>> searchProducts(String query) async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.products}search?search=$query'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<Product> products = [];
        
        if (data is List) {
          products = data.map((item) => Product.fromJson(item)).toList();
        } else if (data['data'] is List) {
          products = (data['data'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'data': products,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Search failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get popular products
  static Future<Map<String, dynamic>> getPopularProducts() async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.products}popular'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<Product> products = [];
        
        if (data is List) {
          products = data.map((item) => Product.fromJson(item)).toList();
        } else if (data['data'] is List) {
          products = (data['data'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'data': products,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load popular products',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get deals/discount products
  static Future<Map<String, dynamic>> getDeals() async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.products}deals'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<Product> products = [];
        
        if (data is List) {
          products = data.map((item) => Product.fromJson(item)).toList();
        } else if (data['data'] is List) {
          products = (data['data'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'data': products,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load deals',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get product detail
  static Future<Map<String, dynamic>> getProductDetail(int productId) async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.products}$productId'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final product = Product.fromJson(data['data'] ?? data);
        return {
          'success': true,
          'data': product,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load product detail',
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
