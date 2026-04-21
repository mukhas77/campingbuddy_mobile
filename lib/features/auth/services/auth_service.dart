import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/token_manager.dart';
import '../models/auth_models.dart';

class AuthService {
  Future<AuthResponse> login(LoginRequest request) async {
    final response = await ApiClient.instance.post(
      ApiConfig.authLogin,
      data: request.toJson(),
    );
    final authResponse = AuthResponse.fromJson(response.data);
    await TokenManager.setTokens(
      authResponse.accessToken,
      authResponse.refreshToken,
      authResponse.accessTokenExpiration,
    );
    return authResponse;
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    final response = await ApiClient.instance.post(
      ApiConfig.authRegister,
      data: request.toJson(),
    );
    final authResponse = AuthResponse.fromJson(response.data);
    await TokenManager.setTokens(
      authResponse.accessToken,
      authResponse.refreshToken,
      authResponse.accessTokenExpiration,
    );
    return authResponse;
  }

  Future<UserDto> getCurrentUser() async {
    final response = await ApiClient.instance.get(ApiConfig.authMe);
    return UserDto.fromJson(response.data);
  }

  Future<void> logout() async {
    final refreshToken = await TokenManager.getRefreshToken();
    if (refreshToken != null) {
      try {
        await ApiClient.instance.post(
          '/api/auth/revoke',
          data: {'refreshToken': refreshToken},
        );
      } catch (_) {}
    }
    await TokenManager.clearTokens();
  }

  Future<void> forgotPassword(String email) async {
    await ApiClient.instance.post(
      '/api/auth/forgot-password',
      data: {'email': email},
    );
  }
}
