class AuthModels {}

// --- Request Models ---

class LoginRequest {
  final String email;
  final String password;
  LoginRequest({required this.email, required this.password});
  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

class RegisterRequest {
  final String email;
  final String username;
  final String password;
  final String confirmPassword;
  final String firstName;
  final String lastName;
  final bool registerAsTourGuide;
  RegisterRequest({
    required this.email,
    required this.username,
    required this.password,
    required this.confirmPassword,
    required this.firstName,
    required this.lastName,
    this.registerAsTourGuide = false,
  });
  Map<String, dynamic> toJson() => {
        'email': email,
        'username': username,
        'password': password,
        'confirmPassword': confirmPassword,
        'firstName': firstName,
        'lastName': lastName,
        'registerAsTourGuide': registerAsTourGuide,
      };
}

class ForgotPasswordRequest {
  final String email;
  ForgotPasswordRequest({required this.email});
  Map<String, dynamic> toJson() => {'email': email};
}

// --- Response Models ---

class UserDto {
  final String id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String? bio;
  final String? avatarUrl;
  final String? phoneNumber;
  final String role;
  final String? gender;
  final String preferredLanguage;
  final String preferredTheme;
  final bool isEmailVerified;
  final String createdAt;
  final String? lastLoginAt;
  final String? interests;

  UserDto({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.bio,
    this.avatarUrl,
    this.phoneNumber,
    required this.role,
    this.gender,
    required this.preferredLanguage,
    required this.preferredTheme,
    required this.isEmailVerified,
    required this.createdAt,
    this.lastLoginAt,
    this.interests,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
        id: json['id'] ?? '',
        email: json['email'] ?? '',
        username: json['username'] ?? '',
        firstName: json['firstName'] ?? '',
        lastName: json['lastName'] ?? '',
        bio: json['bio'],
        avatarUrl: json['avatarUrl'],
        phoneNumber: json['phoneNumber'],
        role: json['role'] ?? 'camper',
        gender: json['gender'],
        preferredLanguage: json['preferredLanguage'] ?? 'en',
        preferredTheme: json['preferredTheme'] ?? 'system',
        isEmailVerified: json['isEmailVerified'] ?? false,
        createdAt: json['createdAt'] ?? '',
        lastLoginAt: json['lastLoginAt'],
        interests: json['interests'],
      );
}

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String accessTokenExpiration;
  final UserDto user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiration,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        accessToken: json['accessToken'],
        refreshToken: json['refreshToken'],
        accessTokenExpiration: json['accessTokenExpiration'],
        user: UserDto.fromJson(json['user']),
      );
}
