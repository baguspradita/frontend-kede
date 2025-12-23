import 'environment.dart';

class ApiConfig {
  // Base URL - menggunakan AppEnvironment untuk support berbagai platform
  static String get baseUrl => AppEnvironment.baseUrl;
  
  // Timeout configuration
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // API Endpoints
  static const String auth = 'auth/';
  static const String categories = 'categories/';
  static const String products = 'products/';
  static const String banners = 'banners';
  static const String cart = 'cart/';
  static const String addresses = 'addresses/';
  static const String orders = 'orders/';
  static const String reviews = 'reviews/';
  static const String favorites = 'favorites/';
  static const String notifications = 'notifications/';
  static const String payments = 'payments/';
  
  // Helper methods
  static String get apiUrl => baseUrl;
  
  static Map<String, String> getHeaders({String? token}) {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }
}
