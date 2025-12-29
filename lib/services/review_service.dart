import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_manager.dart';

class ReviewService {
  /// Create a review for a product in an order
  /// body: { "product_id": int, "rating": int (1-5), "comment": "string", "images": [] }
  static Future<Map<String, dynamic>> createReview({
    required int orderId,
    required int productId,
    required int rating,
    String? comment,
    List<String>? images,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final Map<String, dynamic> body = {
        'product_id': productId,
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
        if (images != null && images.isNotEmpty) 'images': images,
      };

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}$orderId/reviews'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to create review',
        'errors': data['errors']
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get reviews for a product
  static Future<Map<String, dynamic>> getProductReviews(int productId) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.products}$productId/reviews'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to get reviews',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Update a review
  static Future<Map<String, dynamic>> updateReview({
    required int reviewId,
    required int rating,
    String? comment,
    List<String>? images,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final Map<String, dynamic> body = {
        'rating': rating,
        if (comment != null) 'comment': comment,
        if (images != null) 'images': images,
      };

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.reviews}$reviewId'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to update review',
        'errors': data['errors']
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Delete a review
  static Future<Map<String, dynamic>> deleteReview(int reviewId) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.reviews}$reviewId'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to delete review',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}