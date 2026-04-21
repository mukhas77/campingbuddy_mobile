class ApiConfig {
  // Use 10.0.2.2 for Android Emulator accessing localhost
  // Use localhost or 127.0.0.1 for iOS Simulator
  // Use your computer's IP address if testing on a physical device
  static const String baseUrl = 'http://10.0.2.2:5197';

  static String getApiUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }

  static String? getImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }
    return path;
  }

  static List<String> parseImageUrls(String? imageUrls) {
    if (imageUrls == null || imageUrls.trim().isEmpty) return [];

    final raw = imageUrls.trim();
    if (raw.startsWith('[') && raw.endsWith(']')) {
      // Basic split for JSON arrays. Ideally use dart:convert jsonDecode
      // but keeping it simple based on the JS implementation
      var stripped = raw.substring(1, raw.length - 1);
      return stripped
          .split(',')
          .map((url) => url.replaceAll('"', '').replaceAll("'", '').trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return raw
        .split(',')
        .map((url) => url.replaceAll('"', '').replaceAll("'", '').trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  // Endpoints
  static const String authLogin = '/api/auth/login';
  static const String authRegister = '/api/auth/register';
  static const String authRefresh = '/api/auth/refresh';
  static const String authMe = '/api/auth/me';

  static const String tours = '/api/tours';
  static String tourById(String id) => '/api/tours/$id';
  static String joinTour(String id) => '/api/tours/$id/join';

  static const String posts = '/api/posts';
  static String postById(String id) => '/api/posts/$id';

  static const String campingSpots = '/api/campingspots';
  static String campingSpotById(String id) => '/api/campingspots/$id';
}
