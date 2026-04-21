import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenManager {
  static const _storage = FlutterSecureStorage();

  static const _accessTokenKey = 'campingbuddy_access_token';
  static const _refreshTokenKey = 'campingbuddy_refresh_token';
  static const _tokenExpirationKey = 'campingbuddy_token_expiration';

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  static Future<void> setTokens(
      String accessToken, String refreshToken, String expiration) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(key: _tokenExpirationKey, value: expiration);
  }

  static Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _tokenExpirationKey);
  }

  static Future<bool> isTokenExpired() async {
    final expirationStr = await _storage.read(key: _tokenExpirationKey);
    if (expirationStr == null) return true;
    final expirationDate = DateTime.tryParse(expirationStr);
    if (expirationDate == null) return true;
    return expirationDate.isBefore(DateTime.now());
  }
}
