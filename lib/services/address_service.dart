import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/address_model.dart';
import 'token_manager.dart';

class AddressService {
  static Future<Map<String, dynamic>> getAddresses() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<Address> addresses = (data['data'] as List)
            .map((json) => Address.fromJson(json))
            .toList();
        return {'success': true, 'data': addresses, 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to fetch addresses',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> createAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
    required String city,
    required String province,
    required String postalCode,
    double? latitude,
    double? longitude,
    bool isDefault = false,
    bool isSelected = false,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final body = {
        'label': label,
        'recipient_name': recipientName,
        'phone': phone,
        'full_address': fullAddress,
        'city': city,
        'province': province,
        'postal_code': postalCode,
        'is_default': isDefault,
        'is_selected': isSelected,
      };

      if (latitude != null) body['latitude'] = latitude;
      if (longitude != null) body['longitude'] = longitude;

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode(body),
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

  static Future<Map<String, dynamic>> updateAddress({
    required int id,
    String? label,
    String? recipientName,
    String? phone,
    String? fullAddress,
    String? city,
    String? province,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool? isSelected,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final body = <String, dynamic>{};
      if (label != null) body['label'] = label;
      if (recipientName != null) body['recipient_name'] = recipientName;
      if (phone != null) body['phone'] = phone;
      if (fullAddress != null) body['full_address'] = fullAddress;
      if (city != null) body['city'] = city;
      if (province != null) body['province'] = province;
      if (postalCode != null) body['postal_code'] = postalCode;
      if (latitude != null) body['latitude'] = latitude;
      if (longitude != null) body['longitude'] = longitude;
      if (isSelected != null) body['is_selected'] = isSelected;

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}/$id'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to update address',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deleteAddress(int id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}/$id'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to delete address',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> toggleSelectAddress(int id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}/$id/select'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to toggle selection',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> bulkSelectAddresses({
    required List<int> addressIds,
    required bool selected,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}/select'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'address_ids': addressIds,
          'selected': selected,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to update selection',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> setDefaultAddress(int id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addresses}/$id/default'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to set default address',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
