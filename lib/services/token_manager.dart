import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenManager {
  static const _storage = FlutterSecureStorage();
  
  // Keys
  static const String _accessTokenKey = 'access_token';
  static const String _tokenTypeKey = 'token_type';
  static const String _expiresInKey = 'expires_in';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  
  // Save token
  static Future<void> saveToken({
    required String accessToken,
    String tokenType = 'Bearer',
    int? expiresIn,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _tokenTypeKey, value: tokenType);
    if (expiresIn != null) {
      await _storage.write(key: _expiresInKey, value: expiresIn.toString());
    }
  }
  
  // Get token
  static Future<String?> getToken() async {
    return await _storage.read(key: _accessTokenKey);
  }
  
  // Save user info
  static Future<void> saveUserInfo({
    required int userId,
    required String name,
    required String email,
  }) async {
    await _storage.write(key: _userIdKey, value: userId.toString());
    await _storage.write(key: _userNameKey, value: name);
    await _storage.write(key: _userEmailKey, value: email);
  }
  
  // Get user info
  static Future<Map<String, String?>> getUserInfo() async {
    return {
      'id': await _storage.read(key: _userIdKey),
      'name': await _storage.read(key: _userNameKey),
      'email': await _storage.read(key: _userEmailKey),
    };
  }
  
  // Check if logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
  
  // Clear all data
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
  
  // Delete token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _tokenTypeKey);
    await _storage.delete(key: _expiresInKey);
  }
}
