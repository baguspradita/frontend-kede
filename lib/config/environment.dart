import 'package:flutter/foundation.dart';

/// Environment Configuration
/// 
/// Gunakan file ini untuk mengatur environment yang berbeda
/// (development, staging, production)
class AppEnvironment {
  // Current environment
  static const Environment current = Environment.development;
  
  // Get base URL based on environment
  static String get baseUrl {
    switch (current) {
      case Environment.development:
        return _developmentUrl;
      case Environment.staging:
        return _stagingUrl;
      case Environment.production:
        return _productionUrl;
    }
  }
  
  // Development URLs
  static String get _developmentUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api/'; // Web
    }
    
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/'; // Android Emulator
    }
    
    return 'http://127.0.0.1:8000/api/'; // iOS Simulator/Desktop
  }
  
  // Staging URL
  static const String _stagingUrl = 'https://staging-api.example.com/api/';
  
  // Production URL
  static const String _productionUrl = 'https://api.example.com/api/';
  
  // Debug mode
  static bool get isDebug => kDebugMode;
  
  // Log level
  static bool get enableLogging => current != Environment.production;
  
  // Timeout configuration
  static const int connectionTimeout = 30; // seconds
  static const int receiveTimeout = 30; // seconds
}

enum Environment {
  development,
  staging,
  production,
}
