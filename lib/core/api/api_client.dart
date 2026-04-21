import 'package:dio/dio.dart';
import 'api_config.dart';
import 'token_manager.dart';

class ApiClient {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
    },
  ));

  static Dio get instance {
    _dio.interceptors.clear();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final accessToken = await TokenManager.getAccessToken();
        if (accessToken != null) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Token expired or invalid
          final isExpired = await TokenManager.isTokenExpired();
          if (isExpired) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry original request
              final accessToken = await TokenManager.getAccessToken();
              e.requestOptions.headers['Authorization'] = 'Bearer $accessToken';
              try {
                final response = await _dio.request(
                  e.requestOptions.path,
                  options: Options(
                    method: e.requestOptions.method,
                    headers: e.requestOptions.headers,
                  ),
                  data: e.requestOptions.data,
                  queryParameters: e.requestOptions.queryParameters,
                );
                return handler.resolve(response);
              } catch (retryError) {
                return handler.next(e);
              }
            } else {
              // Clear tokens and redirect to login
              await TokenManager.clearTokens();
            }
          }
        }
        return handler.next(e);
      },
    ));
    return _dio;
  }

  static Future<bool> _refreshToken() async {
    try {
      final refreshToken = await TokenManager.getRefreshToken();
      if (refreshToken == null) return false;

      final dioRetry = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
      final response = await dioRetry.post(
        ApiConfig.authRefresh,
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        await TokenManager.setTokens(
          data['accessToken'],
          data['refreshToken'],
          data['accessTokenExpiration'],
        );
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }
}
