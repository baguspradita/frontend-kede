import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_manager.dart';

class AddressService {
  static Future<Map<String, dynamic>> createAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
    required String city,
    required String province,
    required String postalCode,
    bool isDefault = false,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'label': label,
          'recipient_name': recipientName,
          'phone': phone,
          'full_address': fullAddress,
          'city': city,
          'province': province,
          'postal_code': postalCode,
          'is_default': isDefault,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to create address',
        'errors': data['errors']
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
