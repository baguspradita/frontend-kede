import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product_model.dart';
import '../services/token_manager.dart';

class CategoryService {
  // Get all categories
  static Future<Map<String, dynamic>> getCategories() async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<Category> categories = [];
        
        if (data is List) {
          categories = data.map((item) => Category.fromJson(item)).toList();
        } else if (data['data'] is List) {
          categories = (data['data'] as List)
              .map((item) => Category.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'data': categories,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load categories',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get category detail
  static Future<Map<String, dynamic>> getCategoryDetail(int categoryId) async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}$categoryId'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final category = Category.fromJson(data['data'] ?? data);
        return {
          'success': true,
          'data': category,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load category',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get products by category
  static Future<Map<String, dynamic>> getCategoryProducts(int categoryId) async {
    try {
      final token = await TokenManager.getToken();
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}$categoryId/products'),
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
}
