import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';
import '../services/token_manager.dart';

class AuthService {
  // Register
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}register'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Account created successfully',
        };
      } else {
        // If it's a validation error (422), provide the message or default
        String message = data['message'] ?? 'Registration failed';
        if (response.statusCode == 422 && data['errors'] != null) {
          message = 'Validation error: Please check your data';
        }
        
        return {
          'success': false,
          'message': message,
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

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}login'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(data);
        
        // Save token
        await TokenManager.saveToken(
          accessToken: loginResponse.accessToken,
          tokenType: loginResponse.tokenType,
          expiresIn: loginResponse.expiresIn,
        );

        // Save user info
        await TokenManager.saveUserInfo(
          userId: loginResponse.user.id,
          name: loginResponse.user.name,
          email: loginResponse.user.email,
        );

        return {
          'success': true,
          'data': loginResponse,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Logout
  static Future<Map<String, dynamic>> logout() async {
    try {
      final token = await TokenManager.getToken();
      
      if (token != null) {
        final response = await http.post(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}logout'),
          headers: ApiConfig.getHeaders(token: token),
        );

        // Clear token regardless of response
        await TokenManager.clearAll();

        if (response.statusCode == 200) {
          return {
            'success': true,
            'message': 'Logged out successfully',
          };
        }
      }

      // Clear token even if request fails
      await TokenManager.clearAll();
      
      return {
        'success': true,
        'message': 'Logged out',
      };
    } catch (e) {
      // Clear token even on error
      await TokenManager.clearAll();
      
      return {
        'success': true,
        'message': 'Logged out',
      };
    }
  }

  // Forgot Password
  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}forgot-password'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode({
          'email': email,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Password reset link sent',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to send reset link',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get User Profile
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final token = await TokenManager.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated',
        };
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}users/profile'),
        headers: ApiConfig.getHeaders(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final user = User.fromJson(data['data'] ?? data);
        return {
          'success': true,
          'data': user,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get profile',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Update Profile
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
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
        Uri.parse('${ApiConfig.baseUrl}users/profile'),
        headers: ApiConfig.getHeaders(token: token),
        body: jsonEncode({
          'name': name,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Profile updated',
          'data': data['data'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update profile',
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
}
